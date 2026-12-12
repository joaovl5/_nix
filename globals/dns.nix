rec {
  tld = "trll.ing";
  public_vhosts = ["jellyfin" "hermes-telegram-webhook" "i"];
  nameservers = [
    "aaron.ns.cloudflare.com"
    "bella.ns.cloudflare.com"
  ];

  extraZoneConfig.zones = {
    "${tld}" = {
      "" = {
        # dummy values for zones file parser to shut up
        # cannot and dont need to use actual nameservers
        # since it's incompatible with cloudflare dns
        ns.data = ["ns1.example.invalid" "ns2.example.invalid"];

        mx.data = [
          {
            preference = 10;
            exchange = "eu1-smtp.messagingengine.com";
          }
          {
            preference = 20;
            exchange = "eu2-smtp.messagingengine.com";
          }
        ];
        txt.data = "v=spf1 include:spf.messagingengine.com ?all";
      };

      "_dmarc".txt.data = "v=DMARC1; p=none;";
      "fm1._domainkey".cname.data = "fm1.${tld}.dkim.fmhosted.com";
      "fm2._domainkey".cname.data = "fm2.${tld}.dkim.fmhosted.com";
      "fm3._domainkey".cname.data = "fm3.${tld}.dkim.fmhosted.com";
    };
  };
}
