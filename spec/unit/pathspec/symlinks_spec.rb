# frozen_string_literal: true

require 'spec_helper'
require 'pathspec'
require 'fileutils'
require 'tmpdir'

# These use real files because fakefs follows symlinks in File.lstat
describe PathSpec, '#match_tree with symlinks' do
  let(:root) { Dir.mktmpdir }

  before do
    FileUtils.mkdir "#{root}/real"
    FileUtils.touch "#{root}/real/file"
    File.symlink 'real', "#{root}/foo"
  end

  after { FileUtils.remove_entry root }

  it 'does not match a symlink to a directory if the pattern ends with a slash' do
    expect(PathSpec.new('foo/').match_tree(root)).to be_empty
  end

  it 'does not re-include a symlink to a directory if the pattern ends with a slash' do
    expect(PathSpec.new("foo\n!foo/").match_tree(root)).to contain_exactly("#{root}/foo")
  end

  it 'matches a symlink to a directory if the pattern has no trailing slash' do
    expect(PathSpec.new('foo').match_tree(root)).to contain_exactly("#{root}/foo")
  end

  it 'matches a real directory if the pattern ends with a slash' do
    expect(PathSpec.new('real/').match_tree(root)).to contain_exactly("#{root}/real", "#{root}/real/file")
  end

  it 'treats the root as a directory even if it is a symlink' do
    expect(PathSpec.new('*').match_tree("#{root}/foo")).to be_empty
  end
end
