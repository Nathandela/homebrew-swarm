cask "swarm-rust" do
  version "1.0.12"
  sha256 "251d1bf19542b3b20d77e949b5161fcf60dc6a01d36390402b0b40d0be17015d"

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
