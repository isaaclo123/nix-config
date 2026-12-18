{ pkgs, ...}: {
  programs.kitty = {
    enable = true;
    extraConfig = ''
      confirm_os_window_close 0
      single-instance 1
      remember_window_size no

      window_padding_width 6
    '';
    shellIntegration.enableFishIntegration = true;
  };

  home.sessionVariables = {
    TERM = "xterm-kitty";
  };
}
