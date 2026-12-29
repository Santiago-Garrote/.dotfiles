# Restores credentials from the encrypted files in ../../../../secrets.
#
# Every secret is encrypted to one master age key. `just secrets-restore` decrypts
# that key from secrets/master.key.age, protected by a passphrase, into
# ~/.config/age/key.txt. This module then decrypts the rest into place.
#
# A secret is only declared once its .age file exists, so the configuration
# builds before any secret has been encrypted. Add them one at a time.
{ config, lib, ... }:

let
  secretsDir = ../../../../secrets;

  # secrets/<name>.age -> path relative to the home directory
  targets = {
    "ssh-id_ed25519" = ".ssh/id_ed25519";
    "ssh-id_ed25519_austral" = ".ssh/id_ed25519_austral";
    "ssh-id_rsa" = ".ssh/id_rsa";
    "ssh-aurea-deploy" = ".ssh/aurea-deploy";
    "ssh-aurea-staging" = ".ssh/aurea-staging";
    "ssh-snippet-searcher-deploy" = ".ssh/snippet-searcher-deploy";
    "release-app.pem" = ".secrets/release-app.pem";
    "repo-templates-env" = ".config/repo-templates/env";
    "ssh-config" = ".ssh/config";
    "gh-hosts" = ".config/gh/hosts.yml";
    "gh-personal-hosts" = ".config/gh-personal/hosts.yml";
    "gh-faculty-hosts" = ".config/gh-faculty/hosts.yml";
    "gradle-properties" = ".gradle/gradle.properties";
  };

  present = lib.filterAttrs (name: _: builtins.pathExists (secretsDir + "/${name}.age")) targets;
in
{
  age.identityPaths = [ "${config.home.homeDirectory}/.config/age/key.txt" ];

  # symlink = false writes a real file at the target, so a failed decryption
  # can never leave a dangling symlink where ssh expects a key.
  age.secrets = lib.mapAttrs (name: target: {
    file = secretsDir + "/${name}.age";
    path = "${config.home.homeDirectory}/${target}";
    mode = "0600";
    symlink = false;
  }) present;
}
