_: let
  x = {
    "foo" = "bar";
    "big boy" = 5;
  };

  inherit (x) foo "big boy";
in {
  den.aspects.coding.homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [
      chez
      guile

      akku
    ];
  };
}
