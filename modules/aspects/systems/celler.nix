{
  den.aspects = {
    celler-cache-client.nixos = {
      globals,
      lib,
      ...
    }: let
      cache_url = "https://cache.${globals.dns.tld}/main";
    in {
      nix.settings = {
        substituters = lib.mkBefore [cache_url];
        trusted-substituters = [cache_url];
        trusted-public-keys = [globals.hosts.tyrant.celler.cache_public_key];
      };
    };

    tyrant-celler.nixos = {
      config,
      globals,
      inputs,
      lib,
      mylib,
      pkgs,
      ...
    }: let
      s = (mylib.use config).secrets;
      cache_domain = "cache.${globals.dns.tld}";
      api_endpoint = "https://${cache_domain}/";
      jwt_public_key_file = pkgs.writeText "celler-jwt-public-key.pem" globals.hosts.tyrant.celler.jwt_public_key;
      watcher_token = config.sops.secrets.celler_watcher_token.path;
      watcher_config = (pkgs.formats.toml {}).generate "celler-config.toml" {
        default-server = "local";
        servers.local = {
          endpoint = "http://127.0.0.1:8080";
          token-file = watcher_token;
        };
      };
    in {
      imports = [inputs.celler.nixosModules.cellerd];

      sops.secrets.celler_watcher_token = s.mk_secret "${s.dir}/celler.yaml" "watcher_token" {};

      services.cellerd = {
        enable = true;
        settings = {
          listen = "127.0.0.1:8080";
          allowed-hosts = [cache_domain "127.0.0.1:8080"];
          api-endpoint = api_endpoint;
          substituter-endpoint = api_endpoint;
          database.url = "sqlite:///var/lib/cellerd/server.db?mode=rwc";
          storage = {
            type = "local";
            path = "/var/lib/cellerd/storage";
          };
          chunking = {
            nar-size-threshold = 4 * 1024 * 1024;
            min-size = 2 * 1024 * 1024;
            avg-size = 8 * 1024 * 1024;
            max-size = 16 * 1024 * 1024;
          };
          garbage-collection.default-retention-period = "90d";
          jwt.rs256-public-key-file = jwt_public_key_file;
        };
      };

      my.vhosts.celler-cache = {
        target = "cache";
        sources = ["http://127.0.0.1:8080"];
      };

      environment.systemPackages = [pkgs.celler];

      environment.etc."celler/config.toml".source = watcher_config;

      # Do not start cache clients until cellerd finishes its migrations and listens.
      systemd.services.cellerd.serviceConfig.ExecStartPost = "${lib.getExe pkgs.curl} --fail --silent --show-error --retry-connrefused --retry 30 --retry-delay 1 --max-time 3 --output /dev/null http://127.0.0.1:8080/main/nix-cache-info";

      systemd.services.celler-watch-store = {
        description = "Push new Nix store paths to Celler";
        wantedBy = ["multi-user.target"];
        after = ["cellerd.service" "nix-daemon.service"];
        requires = ["cellerd.service"];
        serviceConfig = {
          ExecStart = "${lib.getExe pkgs.celler} watch-store -j 1 main";
          Environment = "XDG_CONFIG_HOME=/etc";
          Restart = "on-failure";
          RestartSec = 10;
        };
      };

      systemd.services.celler-retry = {
        description = "Retry failed Celler uploads";
        startAt = "*-*-* 22:00:00";
        wantedBy = ["nix-gc.service"];
        before = ["nix-gc.service"];
        after = ["cellerd.service"];
        requires = ["cellerd.service"];
        path = [pkgs.celler pkgs.gnused pkgs.systemd];
        serviceConfig = {
          Type = "oneshot";
          StateDirectory = "celler-retry";
          WorkingDirectory = "/var/lib/celler-retry";
          Environment = "XDG_CONFIG_HOME=/etc";
        };
        script = ''
          set -euo pipefail
          # Commit the journal cursor only after saving the failed paths.
          touch cursor
          cp cursor cursor.next
          journalctl -q -o cat -u celler-watch-store.service --cursor-file=cursor.next |
            sed -nE 's|^[^ ]+ ([0-9a-z]{32}-[a-zA-Z0-9+._?=-]+): .*|/nix/store/\1|p' >> pending
          mv cursor.next cursor

          sort -u pending | while IFS= read -r path; do
            if [[ -e "$path" || -L "$path" ]]; then
              printf '%s\n' "$path"
            else
              echo "<4>Cannot retry absent store path: $path" >&2
            fi
          done > available
          if [[ -s available ]] && ! celler push -j 1 --no-closure --stdin main < available; then
            echo "<3>Celler upload retry failed. The paths remain queued." >&2
            exit 1
          fi
          rm pending available
        '';
      };
    };
  };
}
