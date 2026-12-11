{ ... }:
{
  # Claim the iGPU and its HDMI audio with pci-stub so amdgpu/snd_hda_intel never bind them
  boot.kernelParams = [ "pci-stub.ids=1002:13c0,1002:1640" ];
  boot.initrd.kernelModules = [ "pci_stub" ];
  # Module load order isn't controllable, so the softdeps guarantee pci_stub loads first
  boot.extraModprobeConfig = ''
    softdep amdgpu pre: pci_stub
    softdep snd_hda_intel pre: pci_stub
  '';
}
