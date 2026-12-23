{...}: final: prev: {
  # btop 1.4.8's amdgpu sysfs backend skips power/VRAM samples when a card reads 0
  # (e.g. a runtime-suspended dGPU returning EBUSY), and the draw code then calls
  # .back() on the empty deque and segfaults. Drop once fixed upstream.
  btop = prev.btop.overrideAttrs (old: {
    patches = (old.patches or []) ++ [./patches/amdgpu-sysfs-empty-samples.patch];
  });
}
