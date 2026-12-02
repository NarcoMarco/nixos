{ config, pkgs, pkgs-unstable, ... }:
{
  services = {
  	dbus.enable = true;
		picom.enable = true;
		openssh.enable = true;
		spice-vdagentd.enable = true;
		gvfs.enable = true;
		tumbler.enable = true;

		blueman.enable = true;

# 		gnome.gnome-keyring.enable = true;

		upower.enable = true;
		power-profiles-daemon.enable = true;

		wivrn = {
		  enable =  true;
			package = (pkgs.wivrn.override {cudaSupport = true;});
		};

		desktopManager.plasma6.enable = true;
		displayManager.sddm = {
		  enable = true;
		  wayland.enable = true;
		};

		fprintd = {
			enable = true;
		};

		# ollama = {
		# 	enable = true;
		# 	package = pkgs.ollama-cuda;
		# 	environmentVariables = {
		# 		OLLAMA_KEEP_ALIVE = "0";
		# 		OLLAMA_FLASH_ATTENTION = "1";
		# 		OLLAMA_KV_CACHE_TYPE = "q8_0";
		# 		OLLAMA_MAX_LOADED_MODELS = "1";
		# 	};
		# };
		#
		# open-webui = {
		# 	enable = true;
		# 	port = 8080;
		# 	environment = {
		# 		OLLAMA_API_BASE_URL = "http://127.0.0.1:11434";
		# 	};
		# };
  };
}
