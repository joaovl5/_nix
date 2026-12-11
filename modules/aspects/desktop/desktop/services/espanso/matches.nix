{lav, ...}: {
  den.aspects.desktop.homeManager = _: let
    public = lav.public {};
    mk_var = name: type: params: {
      inherit
        name
        type
        params
        ;
    };
    mk_match = trigger: replace: vars: {
      inherit
        trigger
        replace
        vars
        ;
    };
    # mk_secret = trigger: secret_path: (
    #   mk_match trigger "{{secret}}" [
    #     (mk_var "secret" "shell" {cmd = "cat ${secret_path}";})
    #   ]
    # );
  in {
    services.espanso.matches.base.matches = [
      # Shortcuts
      (mk_match "!day" "{{day}}" [(mk_var "day" "date" {format = "%m/%d/%Y";})])
      (mk_match "!time" "{{time}}" [(mk_var "time" "date" {format = "%H:%M";})])
      # Personal
      ## Emails
      (mk_match ";mg" public.emails.google_1 [])
      (mk_match ";mG" public.emails.google_2 [])
      (mk_match ";ml" public.emails.google_3 [])
      (mk_match ";mo" public.emails.outlook [])
      (mk_match ";ms" public.emails.company [])
      ## Links
      (mk_match ";lg" public.links.github [])
      (mk_match ";ll" public.links.linkedin [])
      (mk_match ";lw" public.links.website [])
      ## Other
      (mk_match ";nn" public.details.a [])
      (mk_match ";n1" public.details.b [])
      (mk_match ";n2" public.details.c [])
      (mk_match ";n3" public.details.d [])
    ];
  };
}
