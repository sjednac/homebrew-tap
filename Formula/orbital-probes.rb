# Rendered by .github/workflows/release.yml into the tap's
# Formula/orbital-probes.rb; the @…@ placeholders are filled in per release.
class OrbitalProbes < Formula
  desc "Local MCP servers that read data already on your Mac"
  homepage "https://github.com/sjednac/homebrew-tap"
  version "0.1.2"
  license "MIT"

  depends_on :macos

  if Hardware::CPU.arm?
    url "https://github.com/sjednac/homebrew-tap/releases/download/orbital-probes-v0.1.2/orbital-probes-darwin-arm64.tar.gz"
    sha256 "120c44938d827de5423054bc772ba65d718a976106850d37f86c3e1250643ab3"
  else
    url "https://github.com/sjednac/homebrew-tap/releases/download/orbital-probes-v0.1.2/orbital-probes-darwin-amd64.tar.gz"
    sha256 "53d97ce4aeeb09d73fc762a21a0e69ab79243fe5c52408781ad5a30af85dd58c"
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
      ┌─ orbital-probes ──────────────────────────────────────────
      │
      │  Claude Desktop: open the extension, then click Install
      │    open #{opt_pkgshare}/probe-whatsapp.mcpb
      │
      │  Claude Code: add it to the current project
      │    claude mcp add whatsapp #{opt_bin}/probe-whatsapp
      │
      │  Then give that app (Claude, or your terminal) access:
      │    System Settings → Privacy & Security → Full Disk Access
      │
      │  After `brew upgrade orbital-probes`, restart Claude Desktop.
      └───────────────────────────────────────────────────────────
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
