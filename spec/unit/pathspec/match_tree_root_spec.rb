# frozen_string_literal: true

require 'spec_helper'
require 'pathspec'
require 'fileutils'
require 'tmpdir'

describe PathSpec, '#match_tree and the root' do
  let(:root) { Dir.mktmpdir }

  before do
    FileUtils.touch "#{root}/a.txt"
    FileUtils.touch "#{root}/.hidden"
  end

  after { FileUtils.remove_entry root }

  it 'does not return the root for a pattern that matches dotfiles' do
    expect(PathSpec.new('.*').match_tree(root)).to contain_exactly("#{root}/.hidden")
  end

  it 'does not return the root for a pattern that matches everything' do
    expect(PathSpec.new('**').match_tree(root)).to contain_exactly("#{root}/a.txt", "#{root}/.hidden")
  end

  it 'does not return the root for a regex that matches everything' do
    expect(PathSpec.new('.*', :regex).match_tree(root)).to contain_exactly("#{root}/a.txt", "#{root}/.hidden")
  end

  it 'does not return the root if it ends with a slash' do
    expect(PathSpec.new('.*').match_tree("#{root}/")).to contain_exactly("#{root}/.hidden")
  end
end
