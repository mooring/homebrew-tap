class Mxserver < Formula
  desc "All-in-one Mihomo server: Go control server + MetaCubeXD dashboard"
  homepage "https://github.com/mooring/metacubexd"
  version "1.1.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/mooring/metacubexd/releases/download/mxserver-v#{version}/mxserver-v#{version}-darwin-arm64.tar.gz"
      sha256 "46e04ef267cb2ef853748742f73bb1b8dc3798c1b5ccc141130b462fd07655af"
    end
    on_intel do
      url "https://github.com/mooring/metacubexd/releases/download/mxserver-v#{version}/mxserver-v#{version}-darwin-amd64.tar.gz"
      sha256 "617a00fc0155d5d9f6282f4c3643ff6734e0ef5fe167589892986c3466f27f73"
    end
  end

  def install
    bin.install "mxserver"
    (share/"mxserver").install "ui"
    (share/"mxserver").install "mxserver-kernel-helper.sh" if File.exist?("mxserver-kernel-helper.sh")
  end

  def post_install
    (var/"mxserver").mkpath
    # Write mxserver.env once (random tokens, 0600); init-env keeps
    # an existing file, so tokens survive brew upgrade/restart.
    system bin/"mxserver", "init-env", var/"mxserver/mxserver.env"
  end

  service do
    run [opt_bin/"mxserver",
         "-addr", ":8081",
         "-data", var/"mxserver/data",
         "-profiles", var/"mxserver/profiles",
         "-ui", opt_share/"mxserver/ui",
         "-env", var/"mxserver/mxserver.env"]
    keep_alive true
    log_path var/"log/mxserver.log"
    error_log_path var/"log/mxserver.log"
  end

  def caveats
    <<~EOS
      Dashboard: http://127.0.0.1:8081
      Start with: brew services start mxserver
      Log in with the CONTROL_TOKEN in:
        #{var}/mxserver/mxserver.env
      The mihomo kernel is downloaded and managed by mxserver on
      first run. For TUN/root-kernel mode, install from source with
      `make install-server` instead (privileged helper + sudoers).
    EOS
  end

  test do
    assert_match "listen address", shell_output("#{bin}/mxserver -h 2>&1")
  end
end
