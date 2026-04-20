{
  config,
  lib,
  yaml,
  ...
}:
let
  cfg = config.services.ueransim.ue;
  inherit (lib) mkOption mkEnableOption types;
in
{
  options = {
    enable = mkEnableOption "UE";

    configFile = mkOption {
      type = types.path;
      visible = false;
      default = yaml.generate "ue.yaml" (lib.filterAttrsRecursive (_k: v: v != null) cfg.settings);
      description = ''
        UERANSIM UE configuration file
      '';
    };

    settings = mkOption {
      type = types.submodule {
        freeformType = yaml.type;
        options = {
          supi = mkOption {
            type = types.str;
            description = "IMSI number of the UE. IMSI = [MCC|MNC|MSISDN] (In total 15 digits)";
            example = "imsi-999700000000001";
          };
          mcc = mkOption {
            type = types.str;
            description = "Mobile Country Code value of HPLMN";
            default = "999";
          };
          mnc = mkOption {
            type = types.str;
            description = "Mobile Network Code value of HPLMN (2 or 3 digits)";
            default = "70";
          };
          protectionScheme = mkOption {
            type = types.int;
            description = ''
              SUCI Protection Scheme:
              - 0 for Null-scheme,
              - 1 for Profile A and
              - 2 for Profile B
            '';
            default = 0;
          };
          homeNetworkPublicKey = mkOption {
            type = with types; nullOr str;
            description = "Home Network Public Key for protecting with SUCI Profile A";
            example = "5a8d38864820197c3394b92613b20b91633cbd897119273bf8e4a6f4eec0a650";
            default = null;
          };
          homeNetworkPublicKeyId = mkOption {
            type = with types; nullOr int;
            description = "Home Network Public Key ID for protecting with SUCI Profile A";
            example = 1;
            default = null;
          };
          routingIndicator = mkOption {
            type = with types; nullOr str;
            description = "Routing Indicator";
            default = "0000";
          };

          key = mkOption {
            type = types.str;
            description = "Permanent subscription key";
            example = "8baf473f2f8fd09487cccbd7097c6862";
          };
          op = mkOption {
            type = types.str;
            description = "Operator code (OP or OPC) of the UE";
            example = "8e27b6af0e692e750f32667a3b14605d";
          };
          opType = mkOption {
            type = types.str;
            description = "Authentication Management Field (AMF) value";
            default = "OPC";
          };
          amf = mkOption {
            type = types.str;
            description = "Operator code (OP or OPC) of the UE";
            default = "8000";
          };
          imei = mkOption {
            type = types.str;
            description = "IMEI number of the device. It is used if no SUPI is provided";
            example = "356938035643803";
          };
          imeiSv = mkOption {
            type = types.str;
            description = "IMEISV number of the device. It is used if no SUPI and IMEI is provided";
            example = "4370816125816151";
          };

          tunNetmask = mkOption {
            type = types.str;
            description = "Network mask used for the UE's TUN interface to define the subnet size";
            default = "255.255.255.0";
          };
          useNamespace = mkOption {
            type = types.bool;
            description = "Create the UE TUN interface inside a dedicated Linux network namespace";
            default = false;
          };
          nsNamePrefix = mkOption {
            type = with types; nullOr str;
            description = "Optional prefix used when deriving the namespace name";
            default = "ueransim";
          };

          gnbSearchList = mkOption {
            type = with types; listOf str;
            description = "gNB IP addresses for Radio Link Simulation";
          };

          uacAic = mkOption {
            type = types.submodule {
              freeformType = yaml.type;
              options = {
                mps = mkOption {
                  type = types.bool;
                  default = false;
                };
                mcs = mkOption {
                  type = types.bool;
                  default = false;
                };
              };
            };
            description = "UAC Access Identities Configuration";
            default = { };
          };

          uacAcc = mkOption {
            type = types.submodule {
              freeformType = yaml.type;
              options = {
                normalClass = mkOption {
                  type = types.int;
                  default = 0;
                };
                class11 = mkOption {
                  type = types.bool;
                  default = false;
                };
                class12 = mkOption {
                  type = types.bool;
                  default = false;
                };
                class13 = mkOption {
                  type = types.bool;
                  default = false;
                };
                class14 = mkOption {
                  type = types.bool;
                  default = false;
                };
                class15 = mkOption {
                  type = types.bool;
                  default = false;
                };
              };
            };
            description = "UAC Access Control Class";
            default = { };
          };

          sessions = mkOption {
            type =
              with types;
              listOf (submodule {
                freeformType = yaml.type;
                options = {
                  type = mkOption {
                    type = types.str;
                    default = "IPv4";
                  };
                  apn = mkOption {
                    type = types.str;
                    default = "internet";
                  };
                  slice = mkOption {
                    type = types.submodule {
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
                    };
                    description = "UAC Access Identities Configuration";
                    default = { };
                  };
                };
              });
            description = "Initial PDU sessions to be established";
            default = [ { } ];
          };

          configured-nssai = mkOption {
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
            description = "Configured NSSAI for this UE by HPLMN";
            default = [ { } ];
          };

          default-nssai = mkOption {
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
                    default = 1;
                  };
                };
              });
            description = "Default Configured NSSAI for this UE";
            default = [ { } ];
          };

          integrity = mkOption {
            type = types.submodule {
              freeformType = yaml.type;
              options = {
                IA1 = mkOption {
                  type = types.bool;
                  default = true;
                };
                IA2 = mkOption {
                  type = types.bool;
                  default = true;
                };
                IA3 = mkOption {
                  type = types.bool;
                  default = true;
                };
              };
            };
            description = "Supported integrity algorithms by this UE";
            default = { };
          };

          ciphering = mkOption {
            type = types.submodule {
              freeformType = yaml.type;
              options = {
                EA1 = mkOption {
                  type = types.bool;
                  default = true;
                };
                EA2 = mkOption {
                  type = types.bool;
                  default = true;
                };
                EA3 = mkOption {
                  type = types.bool;
                  default = true;
                };
              };
            };
            description = "Supported encryption algorithms by this UE";
            default = { };
          };

          integrityMaxRate = mkOption {
            type = types.submodule {
              freeformType = yaml.type;
              options = {
                uplink = mkOption {
                  type = types.str;
                  default = "full";
                };
                downlink = mkOption {
                  type = types.str;
                  default = "full";
                };
              };
            };
            description = "Integrity protection maximum data rate for user plane";
            default = { };
          };
        };
      };
      default = { };
    };
  };
}
