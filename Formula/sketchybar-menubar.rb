class SketchybarMenubar < Formula
  desc "Hide SketchyBar while the macOS menu bar is showing"
  homepage "https://github.com/sahil30488/sketchybar-menubar"
  url "https://github.com/sahil30488/sketchybar-menubar/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "a8079f0aa5e8c91eca030437b2325d61e41583a06cbaff90121ba83f65e36532"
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
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sketchybar-menubar --version")
    assert_match "Usage", shell_output("#{bin}/sketchybar-menubar --help")
    assert_match "unknown argument", shell_output("#{bin}/sketchybar-menubar --bogus 2>&1", 2)
  end
end
