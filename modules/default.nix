{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.services.ueransim;
  yaml = pkgs.formats.yaml { };
  inherit (lib)
    mkEnableOption
    mkPackageOption
    mkOption
    types
    mkIf
    getExe'
    ;
in
{
  meta.maintainers = with lib.maintainers; [ felbinger ];

  options.services.ueransim = {
    enable = mkEnableOption "UERANSIM";

    package = mkPackageOption pkgs "ueransim" { };

    gnb = mkOption {
      type = types.submodule (
        import ./gnb.nix {
          inherit
            config
            lib
            yaml
            ;
        }
      );
      default = { };
      description = "gNodeB settings";
    };

    ue = mkOption {
      type = types.submodule (
        import ./ue.nix {
          inherit
            config
            lib
            yaml
            ;
        }
      );
      default = { };
      description = "UE settings";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
    ];

    systemd.services = {
      nr-gnb = mkIf cfg.gnb.enable {
        description = "UERANSIM gNB";
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          ExecStart = "${getExe' cfg.package "nr-gnb"} -c ${cfg.gnb.configFile}";
          Restart = "on-failure";

          # TODO hardening
        };
      };

      nr-ue = mkIf cfg.ue.enable {
        description = "UERANSIM UE";
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          ExecStart = "${getExe' cfg.package "nr-ue"} -c ${cfg.ue.configFile}";
          Restart = "on-failure";

          # TODO hardening
        };
      };
    };
  };
}
