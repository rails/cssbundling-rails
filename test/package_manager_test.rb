# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../lib/cssbundling/package_manager"

class PackageManagerTest < Minitest::Test
  include Cssbundling::PackageManager

  def setup
    @previous_path = ENV["PATH"]
    @project_root = Pathname(Dir.mktmpdir)
    project_root.join("bun").write("#!/bin/sh\n")
    project_root.join("bun").chmod(0755)
    ENV["PATH"] = project_root.to_s
  end

  def teardown
    ENV["PATH"] = @previous_path
    FileUtils.remove_entry(project_root)
  end

  def test_detects_bun_on_path_without_lockfile
    assert_equal :bun, package_manager
  end

  def test_yarn_lockfile_takes_precedence_over_executables
    project_root.join("yarn.lock").write("")
    assert_equal :yarn, package_manager
  end

  def test_installer_defaults_to_yarn_without_lockfile
    select_for_install
    assert_equal "yarn build:css --watch", build_command(with_watch: true)
  end

  def test_installer_uses_bun_with_bun_config
    project_root.join("bun.config.js").write("")
    select_for_install
    assert_equal "bun run build:css --watch", build_command(with_watch: true)
  end

  def test_npm_build_command_with_watch
    project_root.join("yarn.lock").write("")
    project_root.join("package-lock.json").write("")
    select_for_install
    assert_equal "npm run build:css -- --watch", build_command(with_watch: true)
  end

  def test_pnpm_build_command_with_watch
    project_root.join("yarn.lock").write("")
    project_root.join("pnpm-lock.yaml").write("")
    select_for_install
    assert_equal "pnpm run build:css --watch", build_command(with_watch: true)
  end

  private
    attr_reader :project_root
end
