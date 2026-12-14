class Inputbridge < Formula
  desc "Share files and images on a LAN with paired InputBridge devices"
  homepage "https://fourques.github.io/InputBridge/"
  url "https://github.com/Fourques/InputBridge/releases/download/v0.2.1/InputBridge-0.2.1-source.tar.gz"
  version "0.2.1"
  sha256 "e6d8357d92317e626b24fd6df3554c90c3c81f7d77f2c3304ec3e73b3b6718a6"
  license "GPL-3.0-or-later"

  depends_on arch: :arm64
  depends_on :macos
  depends_on "python@3.11"

  resource "pyside6-essentials" do
    url "https://files.pythonhosted.org/packages/bf/d8/053a3a95454ebc5313b3a4a9167b2f959fc6eaee3536b6e4269b75ce9716/PySide6_Essentials-6.7.3-cp39-abi3-macosx_11_0_universal2.whl"
    sha256 "f9e08a4e9e7dc7b5ab72fde20abce8c97df7af1b802d9743f098f577dfe1f649"
  end

  resource "shiboken6" do
    url "https://files.pythonhosted.org/packages/ef/7f/85d2234371fd260393760656e1f5977c0b6e270a0a6aca6bf7231a3e60de/shiboken6-6.7.3-cp39-abi3-macosx_11_0_universal2.whl"
    sha256 "285fe3cf79be3135fe1ad1e2b9ff6db3a48698887425af6aa6ed7a05a9abc3d6"
  end

  resource "cryptography" do
    url "https://files.pythonhosted.org/packages/0b/5d/4a8f770695d73be252331e60e526291e3df0c9b27556a90a6b47bccca4c2/cryptography-46.0.7-cp311-abi3-macosx_10_9_universal2.whl"
    sha256 "ea42cbe97209df307fdc3b155f1b6fa2577c0defa8f1f7d3be7d31d189108ad4"
  end

  resource "cffi" do
    url "https://files.pythonhosted.org/packages/4f/8b/f0e4c441227ba756aafbe78f117485b25bb26b1c059d01f137fa6d14896b/cffi-2.0.0-cp311-cp311-macosx_11_0_arm64.whl"
    sha256 "2de9a304e27f7596cd03d16f1b7c72219bd944e99cc52b84d0145aefb07cbd3c"
  end

  resource "pycparser" do
    url "https://files.pythonhosted.org/packages/a0/e3/59cd50310fc9b59512193629e1984c1f95e5c8ae6e5d8c69532ccc65a7fe/pycparser-2.23-py3-none-any.whl"
    sha256 "e5c6e8d3fbad53479cab09ac03729e0a9faf2bee3db8208a550daf5af81a5934"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/49/d3/b8441a820a491ddfc024b0b0cf0393375b75ea13866d9c66727e54c2fc80/typing_extensions-4.16.0-py3-none-any.whl"
    sha256 "481caa481374e813c1b176ada14e97f1f67a4539ce9cfeb3f350d78d6370c2e8"
  end

  def install
    python = Formula["python@3.11"].opt_bin/"python3.11"
    system python, "-m", "venv", libexec/"venv"
    wheels = resources.map do |wheel|
      dest = buildpath/File.basename(wheel.url)
      cp wheel.cached_download, dest
      dest
    end
    system libexec/"venv/bin/python", "-m", "pip", "install", "--no-index", "--no-deps", *wheels
    system libexec/"venv/bin/python", "-m", "pip", "check"
    # The wheel has little spare Mach-O header space. Keep the install name short.
    site = libexec/"venv/lib/python3.11/site-packages"
    binding = site/"cryptography/hazmat/bindings/_rust.abi3.so"
    lib.install binding
    binding.make_relative_symlink lib/binding.basename
    # Qt SQL drivers are unused and refer to optional external database clients.
    rm_r site/"PySide6/Qt/plugins/sqldrivers"
    libexec.install "inputbridge", "LICENSE", "THIRD_PARTY_NOTICES.md", "requirements.lock.txt"
    (bin/"inputbridge").write <<~SH
      #!/bin/bash
      export PYTHONNOUSERSITE=1
      export PYTHONPATH="#{libexec}"
      exec "#{libexec}/venv/bin/python" -P -m inputbridge --profile "$HOME/Library/Application Support/InputBridge Files" "$@"
    SH
  end

  def caveats
    <<~EOS
      Run inputbridge on a trusted LAN. This edition shares files and images only.
      Copied content can reach all directly paired devices before paste.
      Quit other InputBridge instances before starting. No login item is added.
      For keyboard, mouse and native drag, build the desktop app from source.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/inputbridge --version")
    system bin/"inputbridge", "--language", "en", "--preview", testpath/"preview.png"
    assert_operator (testpath/"preview.png").size, :>, 5000
  end
end
