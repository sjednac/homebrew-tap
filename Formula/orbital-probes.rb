# Rendered by .github/workflows/release.yml into the tap's
# Formula/orbital-probes.rb; the @…@ placeholders are filled in per release.
class OrbitalProbes < Formula
  desc "Local MCP servers that read data already on your Mac"
  homepage "https://github.com/sjednac/homebrew-tap"
  version "0.3.0"
  license "MIT"

  depends_on :macos

  if Hardware::CPU.arm?
    url "https://github.com/sjednac/homebrew-tap/releases/download/orbital-probes-v0.3.0/orbital-probes-darwin-arm64.tar.gz"
    sha256 "e13c4b86b46f7ad1df92655e999b6b9b47c91c0baa802a1c53732d29d6a67346"
  else
    url "https://github.com/sjednac/homebrew-tap/releases/download/orbital-probes-v0.3.0/orbital-probes-darwin-amd64.tar.gz"
    sha256 "fc1d95e1259349dc752ffe68134fa244c33c92a22b59551dd2a899d28a371d62"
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
      │  Then give each probe Full Disk Access (+, then ⌘⇧G):
      │    #{opt_bin}/probe-whatsapp
      │    #{opt_bin}/probe-imessage
      │    System Settings → Privacy & Security → Full Disk Access
      │
      │  After `brew upgrade orbital-probes`, grant them again and
      │  restart Claude Desktop.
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
