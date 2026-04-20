{
  self,
  ...
}:
{
  name = "manual";

  # This repository does not include 5g core network, so we can only test manually

  nodes.machine = {
    imports = [ self.nixosModules.default ];
    services.ueransim = {
      enable = true;
      ue = {
        enable = true;
        settings = {
          supi = "imsi-999700000000001";
          key = "465B5CE8B199B49FAA5F0A2EE238A6BC";
          op = "E8ED289DEBA952E4283B54E88E6183CA";
          imei = "356938035643803";
          imeiSv = "4370816125816151";
          gnbSearchList = [ "127.0.0.1" ];
        };
      };
      gnb = {
        enable = true;
      };
    };
  };

  testScript =
    { nodes, ... }:
    /* python */ ''
      machine.wait_for_unit("nr-gnb.service")
      machine.wait_for_unit("nr-ue.service")

      print(machine.succeed("cat ${nodes.machine.services.ueransim.gnb.configFile}"))
      print(machine.succeed("cat ${nodes.machine.services.ueransim.ue.configFile}"))

      print(machine.succeed("systemctl status nr-gnb"))
      print(machine.succeed("systemctl status nr-ue"))
    '';
}
