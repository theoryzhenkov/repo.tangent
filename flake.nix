{
  description = "Self-hosted, single-user ActivityPub presence with Bluesky syndication";

  inputs.theor-project.url = "github:theoryzhenkov/repo.nix_project";

  outputs =
    { self, theor-project }:
    theor-project.lib.mkProject {
      inherit self;
      families = [
        "ts"
      ];
      # The tests start their own server.
      shell = { pkgs, ... }: { packages = [ pkgs.postgresql_17 ]; };
    };
}
