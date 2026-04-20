{
  config,
  lib,
  yaml,
  ...
}:
let
  cfg = config.services.ueransim.gnb;
  inherit (lib) mkOption mkEnableOption types;
in
{
  options = {
    enable = mkEnableOption "gNodeB";

    configFile = mkOption {
      type = types.path;
      visible = false;
      default = yaml.generate "gnb.yaml" (lib.filterAttrsRecursive (_k: v: v != null) cfg.settings);
      description = ''
        UERANSIM gNodeB configuration file
      '';
    };

    settings = mkOption {
      type = types.submodule {
        freeformType = yaml.type;
        options = {
          mcc = mkOption {
            type = types.str;
            description = "Mobile Country Code value";
            default = "999";
          };
          mnc = mkOption {
            type = types.str;
            description = "Mobile Network Code value (2 or 3 digits)";
            default = "70";
          };

          nci = mkOption {
            type = types.str;
            description = "NR Cell Identity (36-bit)";
            default = "0x000000010";
          };
          idLength = mkOption {
            type = types.int;
            description = "NR gNB ID length in bits [22...32]";
            default = 32;
          };
          tac = mkOption {
            type = types.int;
            description = "Tracking Area Code";
            default = 1;
          };

          linkIp = mkOption {
            type = types.str;
            description = "gNB's local IP address for Radio Link Simulation (Usually same with local IP)";
            default = "127.0.0.1";
          };
          ngapIp = mkOption {
            type = types.str;
            description = "gNB's local IP address for N2 Interface (Usually same with local IP)";
            default = "127.0.0.1";
          };
          gtpIp = mkOption {
            type = types.str;
            description = "gNB's local IP address for N3 Interface (Usually same with local IP)";
            default = "127.0.0.1";
          };

          amfConfigs = mkOption {
            type =
              with types;
              listOf (submodule {
                freeformType = yaml.type;
                options = {
                  address = mkOption {
                    type = types.str;
                    default = "127.0.0.1";
                  };
                  port = mkOption {
                    type = types.port;
                    default = 38412;
                  };
                };
              });
            description = "List of AMF address information";
            default = [ { } ];
          };

          slices = mkOption {
            type =
              with types;
              listOf (submodule {
                freeformType = yaml.type;
                options = {
                  sst = mkOption {
                    type = types.int;
                    default = 1;
                  };
                  sd = mkOption {
                    type = with types; nullOr int;
                    default = null;
                  };
                };
              });
            description = "List of supported S-NSSAIs by this gNB";
            default = [ { } ];
          };

          ignoreStreamIds = mkOption {
            type = types.bool;
            description = "Indicates whether or not SCTP stream number errors should be ignored";
            default = true;
          };

          cellAccessType = mkOption {
            type = types.str;
            description = ''
              Cell access type. When set to one of the satellite types (nr-leo, nr-meo,
              nr-geo, nr-othersat), the gNB attaches the NR-NTN TAI Information extension
              to every UserLocationInformationNR it sends to the AMF. Defaults to "nr".
            '';
            default = "nr";
          };
        };
      };
      default = { };
    };
  };
}
