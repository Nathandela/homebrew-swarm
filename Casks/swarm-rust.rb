cask "swarm-rust" do
  version "1.0.21"
  sha256 "07409ec7a352703100be3296340aa450827620b4e17b981f7d9ba5ff0a2f6e16"

  url "https://github.com/Nathandela/swarm/releases/download/rust%2Fv#{version}/swarm-rust_#{version}_darwin_all.tar.gz"
  name "Swarm Rust"
  desc "Terminal workspace for coding agents"
  homepage "https://github.com/Nathandela/swarm"

  conflicts_with cask: "swarm"

  # The media trust check needs protected ancestors on the real executable path.
  root = "#{Dir.home}/.local/share/swarm-rust-cask/#{version}"
  artifact "swarm", target: "#{root}/swarm"
  artifact "media", target: "#{root}/media"
  binary "swarm"

  preflight do
    Pathname(root).ascend do |directory|
      next unless directory.exist? || directory.symlink?

      info = directory.lstat
      trusted_owner = [0, Process.euid].include?(info.uid)
      protected_path = (info.mode & 0o022).zero? || (info.uid.zero? && info.sticky?)
      unless info.directory? && trusted_owner && protected_path
        raise "Swarm Rust requires an owner-controlled directory at #{directory}"
      end
    end

    # The downloaded archive was verified by the cask's pinned SHA-256.
    system_command "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", staged_path]
  end
end
