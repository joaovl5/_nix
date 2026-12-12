{den, ...}: {
  den.aspects.hardware-tyrant = {
    includes = [
      den.aspects.base-boot-grub
      den.aspects.hardware-facter
      den.aspects.hardware-luks
    ];

    nixos = {
      lib,
      config,
      pkgs,
      ...
    }: let
      cfg = config.my.nix;
      # HPONCFG 4.6 supports the DL380 G7's iLO 3.
      hponcfg = pkgs.stdenv.mkDerivation (final_attrs: {
        pname = "hponcfg";
        version = "4.6.0.5-23";

        src = pkgs.fetchurl {
          url = "https://downloads.linux.hpe.com/SDR/repo/mcp/pool/non-free/hponcfg_${final_attrs.version}._amd64.deb";
          hash = "sha256-z3549O2VAnbgyDn7pjCAvY0Acpi/cAP4femjjSq5xgo=";
        };

        nativeBuildInputs = [pkgs.dpkg pkgs.autoPatchelfHook pkgs.makeWrapper];
        # The CLI opens libhponcfg64.so with dlopen, not DT_NEEDED.
        appendRunpaths = ["$ORIGIN/../lib"];

        installPhase = ''
          runHook preInstall

          install -Dm755 usr/sbin/hponcfg "$out/bin/hponcfg"
          install -Dm644 usr/lib/libhponcfg64.so "$out/lib/libhponcfg64.so"
          install -Dm644 usr/share/doc/hponcfg/copyright "$out/share/doc/hponcfg/copyright"
          wrapProgram "$out/bin/hponcfg" \
            --prefix PATH : "${lib.makeBinPath [pkgs.kmod pkgs.gnugrep pkgs.libxslt]}"

          runHook postInstall
        '';

        meta = {
          description = "HP Lights-Out Online Configuration Utility";
          license = lib.licenses.unfree;
          mainProgram = "hponcfg";
          platforms = ["x86_64-linux"];
          sourceProvenance = [lib.sourceTypes.binaryNativeCode];
        };
      });
    in {
      imports = [./tyrant/_disko.nix];

      my = {
        nix = {
          hostname = "tyrant";
          username = "tyrant";
          email = "vieiraleao2005+tyrant@gmail.com";
          name = "Tyrant";
          is_server = true;
        };
        luks = {
          ssh = {
            enable = true;
          };
        };
      };

      time.timeZone = cfg.timezone;

      environment.systemPackages = [hponcfg];

      networking.useDHCP = lib.mkDefault true;
      networking.usePredictableInterfaceNames = true;

      boot = {
        kernelPackages = pkgs.linuxPackages_latest;
        loader.grub.efiSupport = false;
      };

      nix.settings.max-jobs = lib.mkDefault 6;
    };
  };
}
