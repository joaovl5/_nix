{den, ...}: {
  den.aspects.lavpc.includes = with den.aspects; [
    hardware-lavpc
    celler-cache-client
    lavpc-remote-builder
    guix
    system-astral
    service-ollama
    desktop
  ];
  den.aspects.lavpc.nixos = {lib, ...}: {
    # Let angrr prune system generations before the weekly store GC.
    nix.gc.options = lib.mkForce "";
  };
}
