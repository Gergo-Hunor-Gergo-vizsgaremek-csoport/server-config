install cmd:
```
nix --extra-experimental-features "nix-command flakes" run github:nix-community/nixos-anywhere -- --flake github:Gergo-Hunor-Gergo-vizsgaremek-csoport/server-config#vizsgaremek --build-on local --no-disko-deps root@<target-ip>
```
update cmd:
```
sudo nixos-rebuild switch --refresh --flake github:Gergo-Hunor-Gergo-vizsgaremek-csoport/server-config#vizsgaremek
```
