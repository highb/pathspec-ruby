# frozen_string_literal: true

require 'spec_helper'
require 'pathspec'

describe PathSpec, 'with Pathnames' do
  subject { PathSpec.new("!**/important.txt\n/abc/**\n") }

  it 'returns the Pathnames that match' do
    paths = %w[/def/abc/important.txt /def/abc/ /def/abc/1].map { |path| Pathname.new(path) }

    expect(subject.match_paths(paths, Pathname.new('/def'))).to eq(paths.last(2))
  end

  it 'accepts a Pathname for only the path or only the root' do
    expect(subject.match_path(Pathname.new('/def/abc/1'), '/def')).to be true
    expect(subject.match_path('/def/abc/1', Pathname.new('/def'))).to be true
  end

  it 'accepts windows drive letters' do
    expect(subject.match_path(Pathname.new('C:/def/abc/1'), Pathname.new('C:/def/'))).to be true
  end

  it 'treats a trailing slash as a directory' do
    directories_only = PathSpec.new('abc/')

    expect(directories_only.match_path(Pathname.new('/abc/'))).to be true
    expect(directories_only.match_path(Pathname.new('/abc'))).to be false
  end
end
