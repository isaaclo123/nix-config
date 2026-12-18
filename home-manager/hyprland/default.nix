{ pkgs, lib, specialArgs, ...}: 
let
  inherit (specialArgs) monitors workspaces;
in
{
  imports = [
    ./wofi/default.nix
    ./waybar/default.nix
    ./sway-osd/default.nix
    ./hyprpaper/default.nix
    ./wlogout/default.nix
    ./hyprlock/default.nix
    ./hypridle/default.nix
  ];

  home.packages = with pkgs; [brightnessctl wev hyprshot];

  home.file.".icons/default".source = "${pkgs.vanilla-dmz}/share/icons/Vanilla-DMZ";

  home.sessionVariables = {
    HYPRSHOT_DIR = "$HOME/Pictures/Screenshots";
  };

  wayland.windowManager.hyprland = {
    enable = true;

    settings = {
      monitor = if specialArgs?monitors then (map
        (m:
          let
            resolution = "${toString m.width}x${toString m.height}@${toString m.refreshRate}";
            position  = "${toString m.x}x${toString m.y}";
            transform = "${toString m.transform}";
          in
          "${m.name},${resolution},${position},1,transform,${transform}"
        )
        (monitors)) else ",preferred,auto,1";

      workspace = if specialArgs?workspaces then workspaces else null;

      # gestures = {
      #   workspace_swipe = true;
      #   workspace_swipe_fingers = 3;
      #   workspace_swipe_distance = 100;
      #   workspace_swipe_min_speed_to_force = 5;
      #   workspace_swipe_cancel_ratio = 0.1;
      #   workspace_swipe_touch = true;
      #   workspace_swipe_invert = true;
      # };

      #autostart
      exec-once = [
        "sleep 1.5; nordvpn c"

        # "radicale &"

        # chinese
        "fcitx5 -d -r"
        "fcitx5-remote -r"

        "hyprctl setcursor Vanilla-DMZ 24"
        "calcurse --daemon"
        # "calcurse --datadir=$HOME/.calcurse_work/ --daemon"

        "sleep 1.5; slack -u"
        "sleep 1.5; teams-for-linux --minimized"
        "sleep 1.5; discord --start-minimized"

        "sleep 1.5 && waybar"
      ];

      exec = [
        "turn_off_non_bedroom_lights"
      ];

      decoration.rounding = 4;

      general = {
        border_size = 3;
        layout = "dwindle";
      };

      misc = {
        disable_hyprland_logo = true;
        mouse_move_enables_dpms = true;
        key_press_enables_dpms = false;
      };

      # unscale XWayland
      xwayland = {
        force_zero_scaling = true;
      };

      cursor = {
        inactive_timeout = 10;
        no_warps = true;
      };

      env = [
        "QUTE_QT_WRAPPER, PyQt6"
        "QT_QPA_PLATFORM, wayland"
        "QT_AUTO_SCREEN_SCALE_FACTOR, 1"
        "QT_SCALE_FACTOR_ROUNDING_POLICY, RoundPreferFloor"
      ];

      "$mod" = "SUPER";
      "$terminal" = "kitty";

      dwindle = {
        preserve_split = true;
      };

      master = {
      	new_status = "master";
      };

      input = {
        kb_options="ctrl:nocaps";
        #scroll_factor="0.2";
      };
      
      windowrule = [
        # "float,^(mpv)$"
        "match:class ^(mpv$), tile true"
        "match:class ^(mpv$), suppress_event fullscreen"
        "match:class ^(mpv$), suppress_event maximize"
        "match:class ^(fcitx), pseudo true" # chinese
      ];

      # Move/resize windows with mainMod + LMB/RMB and dragging
      bindm = [
        "$mod, mouse:272, movewindow"
        "$mod, mouse:273, resizewindow"
      ];

      bind = [
        # Screenshot a window
        "$mod, PRINT, exec, HYPRSHOT_DIR=$HOME/Pictures/Screenshots hyprshot -m window"
        "$mod, END, exec, HYPRSHOT_DIR=$HOME/Pictures/Screenshots hyprshot -m window"
        # Screenshot a monitor
        ", PRINT, exec, HYPRSHOT_DIR=$HOME/Pictures/Screenshots hyprshot -m output"
        ", END, exec, HYPRSHOT_DIR=$HOME/Pictures/Screenshots hyprshot -m output"
        # Screenshot a region
        "SHIFT $mod, PRINT, exec, HYPRSHOT_DIR=$HOME/Pictures/Screenshots hyprshot -m region"
        "SHIFT $mod, END, exec, HYPRSHOT_DIR=$HOME/Pictures/Screenshots hyprshot -m region"

        "$mod, D, exec, pkill wofi || wofi --show=drun"
        "$mod, RETURN, exec, $terminal"
        "$mod SHIFT, Q, killactive"
        "$mod CTRL, E, exec, pkill wlogout || wlogout"
        "$mod, SPACE, togglefloating"
        "$mod, B, exec, qutebrowser"
        "$mod, F, fullscreen"
        "$mod, S, pseudo" # dwindle
        "$mod, V, layoutmsg, togglesplit" # dwindle

        "$mod, DELETE, exec, hyprlock" # sleep

	# move focus
        "$mod, h, movefocus, l"
        "$mod, k, movefocus, u"
        "$mod, j, movefocus, d"
        "$mod, l, movefocus, r"

	# move window 
        "$mod SHIFT, h, movewindow, l"
        "$mod SHIFT, k, movewindow, u"
        "$mod SHIFT, j, movewindow, d"
        "$mod SHIFT, l, movewindow, r"

	# workspace
	"$mod, 1, workspace, 1"
	"$mod, 2, workspace, 2"
	"$mod, 3, workspace, 3"
	"$mod, 4, workspace, 4"
	"$mod, 5, workspace, 5"
	"$mod, 6, workspace, 6"
	"$mod, 7, workspace, 7"
	"$mod, 8, workspace, 8"
	"$mod, 9, workspace, 9"
	"$mod, 0, workspace, 10"

	# move to workspace
 	"$mod SHIFT, 1, movetoworkspacesilent, 1"
	"$mod SHIFT, 2, movetoworkspacesilent, 2"
	"$mod SHIFT, 3, movetoworkspacesilent, 3"
	"$mod SHIFT, 4, movetoworkspacesilent, 4"
	"$mod SHIFT, 5, movetoworkspacesilent, 5"
	"$mod SHIFT, 6, movetoworkspacesilent, 6"
	"$mod SHIFT, 7, movetoworkspacesilent, 7"
	"$mod SHIFT, 8, movetoworkspacesilent, 8"
	"$mod SHIFT, 9, movetoworkspacesilent, 9"
	"$mod SHIFT, 0, movetoworkspacesilent, 10"

	# toggle special workspace
	"$mod, TAB, togglespecialworkspace, magic"
	"$mod SHIFT, TAB, movetoworkspace, special:magic"
      ];

      bindel = [
       	# resize window 
        "$mod ALT, l, resizeactive, 10 0"
        "$mod ALT, h, resizeactive, -10 0"
        "$mod ALT, k, resizeactive, 0 -10"
        "$mod ALT, j, resizeactive, 0 10"

        # zephyrus-g14
        ", XF86MonBrightnessUp, exec, brightnessctl s 10%+"
        ", XF86MonBrightnessDown, exec, brightnessctl s 10%-"

        ", XF86KbdBrightnessUp, exec, asusctl -n"
        ", XF86KbdBrightnessDown, exec, asusctl -p"

        # "XF86Launch4, exec, asusctl led-mode -n"

        ", XF86AudioRaiseVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"
        ", XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"


        # Sink volume toggle mute
        ", XF86AudioMute, exec, swayosd-client --output-volume mute-toggle"
        # Source volume toggle mute
        ", XF86AudioMicMute, exec, swayosd-client --input-volume mute-toggle"
        
        # Volume raise with custom value
        ", XF86AudioRaiseVolume, exec, swayosd-client --output-volume raise"
        # Volume lower with custom value
        ", XF86AudioLowerVolume, exec, swayosd-client --output-volume lower"
        
        # Brightness raise
        ", XF86MonBrightnessUp, exec, swayosd-client --brightness raise"
        # Brightness lower
        ", XF86MonBrightnessDown, exec, swayosd-client --brightness lower"
      ];

      # bindl = [
      #   ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
      # ];
    };
  };
}
