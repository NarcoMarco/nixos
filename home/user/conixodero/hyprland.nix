{ config, pkgs, lib, ... }:
let
  inline = lib.generators.mkLuaInline;

  mod         = "SUPER";
  terminal    = "kitty";
  fileManager = "thunar";
  menu        = "rofi -show drun";
  calc        = "rofi -show calc -calc-command-history";

  exec = cmd: ''hl.dsp.exec_cmd("${cmd}")'';

  # bind "KEYS" "<lua dispatcher expr>" <opts or null>
  bind = key: dsp: opts: {
    _args = [ key (inline dsp) ] ++ lib.optional (opts != null) opts;
  };

  directions = [ "left" "right" "up" "down" ];

  dirBinds = lib.concatMap (d: [
    (bind "${mod} + ${d}"         ''hl.dsp.focus({ direction = "${d}" })''       null)
    (bind "${mod} + SHIFT + ${d}" ''hl.dsp.window.swap({ direction = "${d}" })'' null)
  ]) directions;

  workspaceBinds = lib.concatMap (i:
    let key = toString (lib.mod i 10); n = toString i; in [
      (bind "${mod} + ${key}"         "hl.dsp.focus({ workspace = ${n} })"       null)
      (bind "${mod} + SHIFT + ${key}" "hl.dsp.window.move({ workspace = ${n} })" null)
    ]) (lib.range 1 10);

  arrows = { right = [ 1 0 ]; left = [ (-1) 0 ]; up = [ 0 (-1) ]; down = [ 0 1 ]; };

  moveResizeBinds = lib.concatMap (d:
    let
      x = builtins.elemAt arrows.${d} 0;
      y = builtins.elemAt arrows.${d} 1;
      t = n: toString n;
    in [
      (bind "${mod} + ALT + ${d}"
        "hl.dsp.window.move({ x = ${t (x * 30)}, y = ${t (y * 30)}, relative = true })"
        { repeating = true; })
      (bind "${mod} + CTRL + ${d}"
        "hl.dsp.window.resize({ x = ${t (x * 10)}, y = ${t (y * 10)}, relative = true })"
        { repeating = true; })
    ]) (lib.attrNames arrows);

  startup = [
    "dbus-update-activation-environment -- systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP"
    "waypaper --restore"
    "waybar"
    "hypridle"
    "playerctld"
    "bitwarden"
    "nextcloud"
  ];
in
{
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";

    settings = {
      monitor = [
        { output = "eDP-1"; mode = "1920x1200@60"; position = "0x0"; scale = 1; }
        {
          output = "DP-1";
          mode = "3440x1440@240";
          position = "1920x0";
          scale = 1;
          bitdepth = 10;
          cm = "hdr";
          sdr_min_luminance = 0.005;
          sdr_max_luminance = 250;
        }
        { output = ""; mode = "preferred"; position = "auto"; scale = "auto"; }
      ];

      env = [
        { _args = [ "QT_QPA_PLATFORMTHEME" "qt6ct" ]; }
        { _args = [ "QT_QPA_PLATFORM" "wayland" ]; }
        { _args = [ "XCURSOR_SIZE" "24" ]; }
        { _args = [ "HYPRCURSOR_SIZE" "24" ]; }
      ];

      # old `exec-once`
      on = {
        _args = [
          "hyprland.start"
          (inline ("function()\n"
            + lib.concatMapStringsSep "\n" (c: "  hl.exec_cmd(\"${c}\")") startup
            + "\nend"))
        ];
      };

      # old `exec` (every reload)
      exec_cmd = [
        "gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'"
        "gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark'"
      ];

      config = {
        general = {
          gaps_in = 0;
          gaps_out = 0;
          border_size = 2;
          col = {
            active_border = "rgba(b4befeff)";
            inactive_border = "rgba(11111bff)";
          };
          resize_on_border = false;
          allow_tearing = false;
          layout = "dwindle";
        };

        decoration = {
          rounding = 15;
          active_opacity = 1.0;
          inactive_opacity = 0.9;
          shadow.enabled = false;
          blur = {
            enabled = false;
            size = 3;
            passes = 1;
            vibrancy = 0.1696;
          };
        };

        animations.enabled = true;

        dwindle = {
          preserve_split = true;
          force_split = 2;
          permanent_direction_override = true;
        };

        master.new_status = "master";

        misc = {
          force_default_wallpaper = -1;
          disable_hyprland_logo = false;
        };

        input = {
          kb_layout = "us, de";
          kb_options = "grp:alt_space_toggle,caps:escape";
          follow_mouse = 1;
          sensitivity = 0;
          touchpad = {
            natural_scroll = true;
            middle_button_emulation = true;
          };
        };
      };

      curve = [
        { _args = [ "myBezier" { type = "bezier"; points = [ [ 0.05 0.9 ] [ 0.1 1.05 ] ]; } ]; }
      ];

      animation = [
        { leaf = "windows";     enabled = true; speed = 7;  bezier = "myBezier"; }
        { leaf = "windowsOut";  enabled = true; speed = 7;  bezier = "default"; style = "popin 80%"; }
        { leaf = "border";      enabled = true; speed = 10; bezier = "default"; }
        { leaf = "borderangle"; enabled = true; speed = 8;  bezier = "default"; }
        { leaf = "fade";        enabled = true; speed = 7;  bezier = "default"; }
        { leaf = "workspaces";  enabled = true; speed = 6;  bezier = "default"; }
      ];

      gesture = [
        { fingers = 4; direction = "horizontal"; action = "workspace"; }
      ];

      bind = [
        (bind "${mod} + SHIFT + code:201" (exec "vivaldi microslop.com") null)

        (bind "${mod} + Return"       (exec terminal)    null)
        (bind "${mod} + Space"        (exec menu)        null)
        (bind "${mod} + C"            (exec calc)        null)
        (bind "${mod} + E"            (exec fileManager) null)

        (bind "${mod} + SHIFT + Q"     "hl.dsp.window.close()"                         null)
        (bind "${mod} + SHIFT + Space" ''hl.dsp.window.float({ action = "toggle" })'' null)
        (bind "${mod} + SHIFT + E"     "hl.dsp.exit()"                                 null)
        (bind "${mod} + F"             ''hl.dsp.window.fullscreen({ mode = "fullscreen" })'' null)

        (bind "${mod} + V" ''hl.dsp.layout("preselect d")'' null)
        (bind "${mod} + B" ''hl.dsp.layout("preselect r")'' null)
        (bind "${mod} + P" "hl.dsp.window.pseudo()"        null)
        (bind "${mod} + J" ''hl.dsp.layout("togglesplit")'' null)

        (bind "${mod} + PRINT"         (exec "hyprshot -m region")          null)
        (bind "PRINT"                  (exec "grimblast copysave area")     null)
        (bind "${mod} + SHIFT + PRINT" (exec "grimblast copysave screen")   null)

        (bind "${mod} + S"         ''hl.dsp.workspace.toggle_special("magic")''             null)
        (bind "${mod} + SHIFT + S" ''hl.dsp.window.move({ workspace = "special:magic" })'' null)

        (bind "${mod} + mouse_down" ''hl.dsp.focus({ workspace = "e+1" })'' null)
        (bind "${mod} + mouse_up"   ''hl.dsp.focus({ workspace = "e-1" })'' null)

        # mouse move/resize
        (bind "${mod} + mouse:272" "hl.dsp.window.drag()"   { mouse = true; })
        (bind "${mod} + mouse:273" "hl.dsp.window.resize()" { mouse = true; })

        # audio / brightness
        (bind "XF86AudioMute"        (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") null)
        (bind "XF86AudioRaiseVolume" (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+") { repeating = true; })
        (bind "XF86AudioLowerVolume" (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-") { repeating = true; })
        (bind "XF86MonBrightnessUp"   (exec "brightnessctl s +5%") { repeating = true; })
        (bind "XF86MonBrightnessDown" (exec "brightnessctl s 5%-") { repeating = true; })

        (bind "XF86AudioPlay" (exec "playerctl play-pause") { locked = true; })
        (bind "XF86AudioNext" (exec "playerctl next")       { locked = true; })
        (bind "XF86AudioPrev" (exec "playerctl previous")   { locked = true; })

        # lid
        (bind "switch:on:Lid Switch" (exec "hyprlock") { locked = true; })
      ]
      ++ dirBinds
      ++ workspaceBinds
      ++ moveResizeBinds;

      window_rule = [
        {
          name = "fusion360-no-follow-mouse";
          match = { class = "^(fusion360.exe)$"; };
          no_follow_mouse = true;
        }
        {
          name = "suppress-maximize-events";
          match = { class = ".*"; };
          suppress_event = "maximize";
        }
      ];
    };
  };

  services.hypridle = {
    enable = true;

	settings = {
	  general = {
	    lock_cmd = "pidof hyprlock || hyprlock";
		before_sleep_cmd = "loginctl lock-session";
		after_sleep_cmd = "hyprctl dispatch dpms on";
	  };

	  listener = [
		{	
	      timeout = 150;
		  on-timeout = "brightnessctl -s set 10%";
		  on-resume = "brightnessctl -r";
		}
		{
		  timeout = 600;
		  on-timeout = "loginctl lock-session";
		}
		{
		  timeout = 660;
		  on-timeout = "hyprctl dispatch dpms off";
		  on-resume = "hyprctl dispatch dpms on";
		}
		{
		  timeout = 1800;
		  on-timeout = "systemctl suspend";
		}
	  ];
	};
  };

  # Hyprlock
  programs.hyprlock = {
    enable = true;

	sourceFirst = true;

	settings = {
	  source = [    
	    "$HOME/.cache/wal/colors-hyprland.conf"
	  ];

	  general = {
	    hide_cursor = false;
	  };

	  background = {
	    path = "screenshot";
	    blur_passes = 2;
	    contrast = 1;
	    brightness = 0.75;
	    vibrancy = 0.2;
	    vibrancy_darkness = 0.2;
	  };

	  input-field = {
	    size = "250, 60";
	    outline_thickness = 2;
	    dots_size = 0.2;
	    dots_spacing = 0.35;
	    dots_center = true;
	    outer_color = "rgba(0, 0, 0, 0)";
	    inner_color = "rgba(0, 0, 0, 0.5)";
	    font_color = "$foreground";
	    fade_on_empty = false;
	    rouding = -1;
	    check_color = "rgb(204, 136, 34)";
	    placeholder_text = ''<i><span foreground="##cdd6f4">Input Password...</span></i>'';
	    hide_input = false;
	    halign = "center";
	    valign = "center";
	  };

	  label = {
	    text = ''cmd[update:1000] echo "$(date +"%-I:%M")"'';
	    color = "$foreground";
	    font_size = 95;
	    font_family = "JetBrains Mono Extrabold";
	    position = "0, 200";
	    halign = "center";
	    valign = "center";
	  };	
	};
  };
}
