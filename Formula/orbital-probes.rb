# Rendered by .github/workflows/release.yml into the tap's
# Formula/orbital-probes.rb; the @…@ placeholders are filled in per release.
class OrbitalProbes < Formula
  desc "Local MCP servers that read data already on your Mac"
  homepage "https://github.com/sjednac/homebrew-tap"
  version "0.2.0"
  license "MIT"

  depends_on :macos

  if Hardware::CPU.arm?
    url "https://github.com/sjednac/homebrew-tap/releases/download/orbital-probes-v0.2.0/orbital-probes-darwin-arm64.tar.gz"
    sha256 "e2b1b3c75517982191a5b9c1a8b48522f0b7b3caeb8185ded53814eac39adc95"
  else
    url "https://github.com/sjednac/homebrew-tap/releases/download/orbital-probes-v0.2.0/orbital-probes-darwin-amd64.tar.gz"
    sha256 "df114ae0bf2763fe9192e717869e1fd1adef889aa0adc71936fa91cb9b137138"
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
      │  Claude Desktop: open the extension of each probe you want,
      │  then click Install
      │    open #{opt_pkgshare}/probe-whatsapp.mcpb
      │    open #{opt_pkgshare}/probe-imessage.mcpb
      │
      │  Claude Code: add the probes you want to the current project
      │    claude mcp add whatsapp #{opt_bin}/probe-whatsapp
      │    claude mcp add imessage #{opt_bin}/probe-imessage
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
    %w[probe-whatsapp probe-imessage].each do |probe|
      # Read the reply before closing stdin: the probe exits on EOF without answering.
      reply = IO.popen(bin/probe, "r+") do |io|
        io.puts init
        io.gets.tap { io.close_write }
      end
      assert_match "\"version\":\"#{version}\"", reply
      assert_path_exists pkgshare/"#{probe}.mcpb"
    end
  end
end
