install cmd:
```
# Partition, format and mount the disk at /mnt
sudo nix --extra-experimental-features "nix-command flakes" run github:nix-community/disko/latest -- --mode destroy,format,mount --flake github:Gergo-Hunor-Gergo-vizsgaremek-csoport/server-config#vizsgaremek

# Install; the store and temp files go to /mnt, not RAM
sudo mkdir -p /mnt/tmp
sudo TMPDIR=/mnt/tmp nixos-install --flake github:Gergo-Hunor-Gergo-vizsgaremek-csoport/server-config#vizsgaremek --no-root-passwd
```
