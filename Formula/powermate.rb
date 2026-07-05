class Powermate < Formula
  desc "Driver-free Griffin PowerMate USB knob for modern macOS"
  homepage "https://github.com/curtiside/powermate-macos"
  url "https://github.com/curtiside/powermate-macos/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "b2eb263b20beacfa52e67f449c8d44f9c7494b0c2d7c222e3c3bdbeb1d058012"
  license "MIT"
  head "https://github.com/curtiside/powermate-macos.git", branch: "master"

  depends_on :macos

  def install
    # Native-arch build (brew convention); the repo's `make build` makes a
    # universal binary for releases, which brew doesn't need.
    system "swiftc", "-O", "-swift-version", "5", "powermate.swift", "-o", "powermate"
    bin.install "powermate"
    pkgshare.install "powermate.conf.example"
    pkgshare.install "karabiner-block-volume.sh"
  end

  service do
    run [opt_bin/"powermate"]
    keep_alive true
    process_type :background
    log_path var/"log/powermate.log"
    error_log_path var/"log/powermate.log"
  end

  def caveats
    <<~EOS
      macOS gates HID input: grant Input Monitoring to
        #{opt_bin}/powermate
      in System Settings > Privacy & Security > Input Monitoring.

      Run at login (per-user LaunchAgent, logs to #{var}/log/powermate.log):
        brew services start powermate

      Works with no config (turn = volume, press = mute). To customize:
        mkdir -p ~/.config/powermate
        cp #{opt_pkgshare}/powermate.conf.example ~/.config/powermate/powermate.conf
        brew services restart powermate

      If you previously installed from source with `make install`, remove that
      copy first (`make uninstall` in the source repo) so two agents don't
      both drive the knob.
    EOS
  end

  test do
    assert_match "powermate #{version}", shell_output("#{bin}/powermate --version")
    system bin/"powermate", "--selftest"
  end
end
