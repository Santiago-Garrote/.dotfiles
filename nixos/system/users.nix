{
  users.users.garro = {
    isNormalUser = true;
    description = "Santiago Garrote";

    extraGroups = [
      "gamemode" # let gamemode change CPU governor without a password prompt
      "networkmanager" # manage network connections without root
      "wheel" # sudo access
    ];
  };
}
