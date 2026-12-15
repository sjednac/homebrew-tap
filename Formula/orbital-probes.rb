# Rendered by .github/workflows/release.yml into the tap's
# Formula/orbital-probes.rb; the @…@ placeholders are filled in per release.
class OrbitalProbes < Formula
  desc "Local MCP servers that read data already on your Mac"
  homepage "https://github.com/sjednac/homebrew-tap"
  version "0.1.1"
  license "MIT"

  depends_on :macos

  if Hardware::CPU.arm?
    url "https://github.com/sjednac/homebrew-tap/releases/download/orbital-probes-v0.1.1/orbital-probes-darwin-arm64.tar.gz"
    sha256 "143b43c67769fd2f5c1b973f2912440fd379145b7fe154a261b87e6d55b18aac"
  else
    url "https://github.com/sjednac/homebrew-tap/releases/download/orbital-probes-v0.1.1/orbital-probes-darwin-amd64.tar.gz"
    sha256 "31b50d484d920dce516c513e64442522cbd8ab4744d392ce45b53c7ebf9150d6"
  end

  def install
    bin.install Dir["bin/*"]
    # Each Claude Desktop extension runs the probe at its opt path, so
    # `brew upgrade` updates what Claude Desktop runs without reinstalling it.
    pkgshare.mkpath
    Dir["mcpb/*"].each do |dir|
      probe = File.basename(dir)
      inreplace "#{dir}/manifest.json", "@COMMAND@", (opt_bin/probe).to_s
      cd(dir) { system "zip", "-q", pkgshare/"#{probe}.mcpb", "manifest.json" }
    end
  end

  def caveats
    <<~EOS
      Install a probe in Claude Desktop by opening its extension:
        open #{opt_pkgshare}/probe-whatsapp.mcpb

      Or add it to Claude Code:
        claude mcp add whatsapp #{opt_bin}/probe-whatsapp

      The app that launches a probe (Claude Desktop, or your terminal)
      needs access to the other app's data: System Settings → Privacy &
      Security → Full Disk Access.
    EOS
  end

  test do
    init = '{"jsonrpc":"2.0","id":1,"method":"initialize","params":' \
           '{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"brew","version":"0"}}}'
    # Read the reply before closing stdin: the probe exits on EOF without answering.
    reply = IO.popen(bin/"probe-whatsapp", "r+") do |io|
      io.puts init
      io.gets.tap { io.close_write }
    end
    assert_match "\"version\":\"#{version}\"", reply
    assert_path_exists pkgshare/"probe-whatsapp.mcpb"
  end
end
