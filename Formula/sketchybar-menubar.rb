class SketchybarMenubar < Formula
  desc "Hide SketchyBar while the macOS menu bar is showing"
  homepage "https://github.com/sahil30488/sketchybar-menubar"
  url "https://github.com/sahil30488/sketchybar-menubar/archive/refs/tags/v0.1.5.tar.gz"
  sha256 "a7b50414921aae0f9d13dd758cc52ed61f698a280f729a11e5dc246e55133d87"
  license "MIT"
  head "https://github.com/sahil30488/sketchybar-menubar.git", branch: "main"

  depends_on macos: :ventura

  def install
    system "swift", "build", "--disable-sandbox", "--configuration", "release"
    bin.install ".build/release/sketchybar-menubar"
  end

  service do
    run opt_bin/"sketchybar-menubar"
    # Restart after a crash, but not after a clean exit: it exits with an error only when
    # it cannot work at all (sketchybar not found, or an unsupported macOS).
    keep_alive crashed: true
    process_type :interactive
    environment_variables PATH: std_service_path_env
    log_path var/"log/sketchybar-menubar.log"
    error_log_path var/"log/sketchybar-menubar.log"
  end

  def caveats
    <<~EOS
      Turn on "Automatically hide and show the menu bar" in System Settings > Control Center.

      Run only one copy: either `brew services start sketchybar-menubar`, or start it from
      your sketchybarrc. If you used sketchybar-toggle, stop it first.

      With the brew service, add this as the last line of your sketchybarrc, so a SketchyBar
      reload or restart does not leave the bar over the menu bar:
        sketchybar-menubar --resync
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sketchybar-menubar --version")
    assert_match "Usage", shell_output("#{bin}/sketchybar-menubar --help")
    assert_match "unknown argument", shell_output("#{bin}/sketchybar-menubar --bogus 2>&1", 2)
  end
end
