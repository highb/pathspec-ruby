# frozen_string_literal: true

require 'spec_helper'
require 'pathspec'

describe PathSpec, 'with badly encoded lines' do
  it 'still applies the other git patterns' do
    spec = PathSpec.new("foo\ncaf\xE9\nbar")
    expect(spec.match('foo')).to be true
    expect(spec.match('bar')).to be true
    expect(spec.match('baz')).to be false
  end

  it 'accepts a badly encoded comment' do
    expect(PathSpec.new("# caf\xE9\nfoo").match('foo')).to be true
  end

  it 'still applies the other regex patterns' do
    expect(PathSpec.new("foo\ncaf\xE9\nbar", :regex).match('bar')).to be true
  end

  it 'reads valid UTF-8 labelled as US-ASCII, as files are when LANG=C' do
    spec = PathSpec.new((+"café\nfoo").force_encoding(Encoding::US_ASCII))
    expect(spec.match('café')).to be true
    expect(spec.match('foo')).to be true
  end

  it 'does not change the string it was given' do
    lines = +"caf\xE9\nfoo"
    expect { PathSpec.new(lines) }.not_to(change { [lines.b, lines.encoding] })
  end
end
