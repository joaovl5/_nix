_: {
  den.aspects.desktop.homeManager = {
    inputs,
    system,
    ...
  }: {
    home.packages = [
      inputs.sable-next.packages.${system}.sable-desktop
    ];
  };
}
