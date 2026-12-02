{ pkgs, pkgs-unstable, nixpkgs, ...}:

{
  home.packages = with pkgs; [
    pkgs.gcc
    (pkgs.python3.withPackages (python-pkgs: [
      python-pkgs.pip
      python-pkgs.requests
    ]))

		python3Packages.transformers

		bottles
		yad
    obsidian
    vlc
    catppuccin
    catppuccin-cursors.mochaLavender
    catppuccin-fcitx5
    catppuccin-gtk
    catppuccin-qt5ct
    papirus-folders
    dconf-editor
    catimg
    waypaper
    matugen
    imagemagick
    libadwaita
    luarocks
		grimblast
		# bitwarden-desktop
		#spotify
		#papirus-icon-theme
		kora-icon-theme
		localsend
		moonlight-qt
		calibre
		arduino-ide
		haskell.compiler.ghcHEAD
		cmatrix
		libreoffice
		emacs
		prusa-slicer
		protonplus
		protonup-qt
		winetricks
		easyeffects
		wineWow64Packages.stable
		vivaldi
		pear-desktop
		# heroic

		sillytavern
  ];
}
