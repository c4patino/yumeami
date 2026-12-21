{
  config,
  inputs,
  lib,
  namespace,
  ...
}: let
  inherit (lib) concatMap listToAttrs mapAttrs mkEnableOption mkIf optionalAttrs types;
  inherit (lib.${namespace}) getAttrByNamespace mkListOpt mkNullableOpt mkOpt mkOptAttrset mkOptionsWithNamespace mkRequiredOpt;
  base = "${namespace}.hardware.disko";
  cfg = getAttrByNamespace config base;

  zpoolRootFsOptions = {
    compression = "zstd";
    canmount = "off";
    "com.sun:auto-snapshot" = "false";
  };

  ## A disk holding a single partition that spans the whole disk and belongs
  ## to the given zpool.
  mkPoolDisk = pool: device: {
    name = device;
    value = {
      inherit device;
      type = "disk";
      content = {
        type = "gpt";
        partitions.root = {
          name = "root";
          size = "100%";
          content = {
            type = "zfs";
            inherit pool;
          };
        };
      };
    };
  };

  mainDisk = {
    main = {
      device = cfg.main;
      type = "disk";
      content = {
        type = "gpt";
        partitions =
          {
            boot = {
              name = "boot";
              size = "3M";
              type = "EF02";
            };
            esp = {
              name = "ESP";
              size = "512M";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
              };
            };
          }
          // optionalAttrs (cfg.swapSize != null) {
            swap = {
              size = cfg.swapSize;
              content = {
                type = "swap";
                resumeDevice = true;
              };
            };
          }
          // {
            root = {
              name = "root";
              inherit (cfg) size;
              content = {
                type = "zfs";
                pool = "zroot";
              };
            };
          };
      };
    };
  };

  extraDisks =
    cfg.extras
    |> map (mkPoolDisk "zroot")
    |> listToAttrs;

  poolDisks =
    cfg.pools
    |> concatMap (pool: map (mkPoolDisk pool.name) pool.disks)
    |> listToAttrs;

  poolConfigs =
    cfg.pools
    |> map (pool: {
      inherit (pool) name;
      value = {
        type = "zpool";
        inherit (pool) mode;
        rootFsOptions = zpoolRootFsOptions;
        datasets =
          pool.datasets
          |> mapAttrs (_: ds: {
            type = "zfs_fs";
            inherit (ds) mountpoint options;
          });
      };
    })
    |> listToAttrs;
in {
  imports = [
    inputs.disko.nixosModules.default
  ];

  options = with types;
    mkOptionsWithNamespace base {
      enable = mkEnableOption "disko-managed ZFS disk layout";

      main = mkRequiredOpt str "Primary device holding the boot, ESP, swap and zroot partitions.";
      size = mkOpt str "100%" "Size of the zroot partition on the primary device.";
      swapSize = mkNullableOpt str "32G" "Size of the swap partition on the primary device, or null for no swap.";
      extras = mkListOpt str [] "Additional devices to add wholly to zroot.";

      pools = mkListOpt (submodule {
        options = {
          name = mkRequiredOpt str "Name of the zpool.";
          mode = mkOpt str "" "zpool vdev mode (e.g. \"mirror\", \"raidz\"); empty for a plain stripe.";
          disks = mkListOpt str [] "Devices that make up the zpool.";
          datasets = mkOptAttrset (submodule {
            options = {
              mountpoint = mkNullableOpt str null "Mountpoint of the dataset.";
              options = mkOptAttrset str {} "ZFS properties for the dataset.";
            };
          }) {} "Datasets to create in the zpool.";
        };
      }) [] "Additional zpools, each built from its own set of disks.";
    };

  config = mkIf cfg.enable {
    disko.devices = {
      disk = mainDisk // extraDisks // poolDisks;
      zpool =
        {
          zroot = {
            type = "zpool";
            rootFsOptions = zpoolRootFsOptions;

            datasets = {
              root = {
                type = "zfs_fs";
                mountpoint = "/";
                options = {
                  relatime = "on";
                };
              };
              persist = {
                type = "zfs_fs";
                mountpoint = "/persist";
                options = {
                  mountpoint = "legacy";
                  relatime = "on";
                };
              };
              nix = {
                type = "zfs_fs";
                mountpoint = "/nix";
                options = {
                  atime = "off";
                };
              };
            };
          };
        }
        // poolConfigs;
    };
  };
}
