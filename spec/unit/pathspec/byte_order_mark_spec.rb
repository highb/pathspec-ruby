# frozen_string_literal: true

require 'spec_helper'
require 'pathspec'
require 'tempfile'

describe PathSpec, '.from_filename with a byte order mark' do
  def load_spec(content, type = :git)
    Tempfile.create('spec') do |file|
      file.binmode
      file.write(content)
      file.close
      PathSpec.from_filename(file.path, type)
    end
  end

  it 'matches the first git pattern' do
    spec = load_spec("\xEF\xBB\xBFfoo\nbar\n")
    expect(spec.match('foo')).to be true
    expect(spec.match('bar')).to be true
  end

  it 'ignores a comment on the first line' do
    expect(load_spec("\xEF\xBB\xBF# foo\n").specs).to be_empty
  end

  it 'matches the first regex pattern' do
    expect(load_spec("\xEF\xBB\xBF^foo$\n", :regex).match('foo')).to be true
  end

  it 'only skips it at the start of the file' do
    expect(load_spec("foo\n\xEF\xBB\xBFbar\n").match('bar')).to be false
  end

  it 'still loads a file that is shorter than the mark' do
    expect(load_spec('a').match('a')).to be true
    expect(load_spec('')).to be_empty
  end
end
