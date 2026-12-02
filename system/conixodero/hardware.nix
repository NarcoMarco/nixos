{ config, pkgs, ... }:

{

  hardware = {

		enableRedistributableFirmware = true;

		firmware = [
			(let spkId = "1"; in
			 pkgs.runCommand "tas2783-8ea6-compat" { nativeBuildInputs = [ pkgs.zstd ]; } ''
				src=${pkgs.linux-firmware}/lib/firmware/ti/audio/tas2783
				mkdir -p $out/lib/firmware
				for a in 0x9 0xC; do
					f=$src/8EA6-${spkId}-2-$a.bin
					if [ -e $f.zst ]; then
						zstd -d -q $f.zst -o $out/lib/firmware/8EA6-2-$a.bin
					else
						cp $f $out/lib/firmware/8EA6-2-$a.bin
					fi
				done
			'')
		];

    bluetooth.enable = true;

    graphics = {
      enable = true;
			enable32Bit = true;
    };
  };
}
