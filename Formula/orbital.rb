# Rendered by .github/workflows/release.yml into the tap's Formula/orbital.rb;
# the @…@ placeholders are filled in per release.
class Orbital < Formula
  desc "Private, encrypted board for you and all your agents"
  homepage "https://github.com/sjednac/homebrew-tap"
  version "0.4.0"
  license :cannot_represent

  depends_on :macos

  if Hardware::CPU.arm?
    url "https://github.com/sjednac/homebrew-tap/releases/download/orbital-v0.4.0/orbital-darwin-arm64.tar.gz"
    sha256 "3a3793eecc89feb3f39fa9b02e1774e78b5b982d7d7d80cddecc974f9587eb60"
  else
    url "https://github.com/sjednac/homebrew-tap/releases/download/orbital-v0.4.0/orbital-darwin-amd64.tar.gz"
    sha256 "ae57b860900b46e0664a5e979192d0d1af5985ea26b50781caa61a2585ec7bca"
  end

  def install
    bin.install "orbital"
  end

  service do
    run opt_bin/"orbital"
    keep_alive true
    log_path var/"log/orbital.log"
    error_log_path var/"log/orbital.log"
  end

  def caveats
    <<~EOS
      Once the service runs (see below), open http://127.0.0.1:4621
      and, in Chrome, click the Install icon in the address bar to get
      Orbital as an app.

      Orbital locks on every restart (including upgrades): unlock it
      with your password. After `brew upgrade orbital`, run:
        brew services restart orbital

      Your data lives in ~/.orbital and survives uninstalling.
    EOS
  end

  test do
    port = free_port
    ENV["ORBITAL_DATA_DIR"] = (testpath/"data").to_s
    ENV["ORBITAL_ADDR"] = "127.0.0.1:#{port}"
    pid = spawn bin/"orbital"
    begin
      sleep 2
      assert_equal "ok", shell_output("curl -sf http://127.0.0.1:#{port}/healthz")
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
