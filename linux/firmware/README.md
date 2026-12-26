# Firmware files that Linux does not ship

Not synced by `dotsync` (they belong in `/usr/lib/firmware`, which needs sudo). Install by hand
on the machine that needs them.

## brcmfmac43241b4-sdio.txt

Calibration (NVRAM) file for the Broadcom BCM43241 Wi-Fi chip on SDIO, used on the Intel
"Harris Beach" Haswell ultrabook development platform (HSBUB-SDS).

Symptom without it: no Wi-Fi networks at all, and in `sudo dmesg | grep brcmf`:

    Direct firmware load for brcm/brcmfmac43241b4-sdio.txt failed with error -2
    brcmf_sdio_htclk: HT Avail timeout

The chip's driver and firmware binary come with `linux-firmware`, but this per-board text file
does not, and this platform does not expose it as a UEFI variable either.

This copy is `brcmfmac43241b4-sdio.Intel Corp.-VALLEYVIEW C0 PLATFORM.txt` from `linux-firmware`
with two lines changed: `ccode=US` and `regrev=0`. With the original `ccode=DE` the chip works
on 2.4 GHz only and does not see 5 GHz networks on channels 149 and up.

Install and reboot:

    sudo install -m 644 linux/firmware/brcmfmac43241b4-sdio.txt /usr/lib/firmware/brcm/brcmfmac43241b4-sdio.txt

Measured after the fix: 5 GHz, channel 149, 300 Mbit/s link.
