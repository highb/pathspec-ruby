# frozen_string_literal: true

require 'spec_helper'
require 'pathspec'

describe PathSpec, 'with ./ or // in the path' do
  subject { PathSpec.new "/coverage/\nsrc/*.o\n?/top.txt\n" }

  it { is_expected.to match('./coverage/x') }
  it { is_expected.to match('.//coverage/x') }
  it { is_expected.to match('src//a.o') }
  it { is_expected.to match('src/.//./a.o') }
  it { is_expected.not_to match('./top.txt') }

  it 'keeps the slash that marks a directory' do
    expect(subject).to match('./coverage/')
    expect(subject).to match('coverage/.')
    expect(subject).not_to match('./coverage')
  end

  it 'returns the matching specs' do
    expect(subject.specs_matching('./src//a.o').map(&:to_s)).to eq ['src/*.o']
  end

  it 'leaves other names with dots alone' do
    expect(PathSpec.new('/.env')).to match('./.env')
    expect(PathSpec.new('/a./b')).to match('a./b')
    expect(PathSpec.new('/..a/b')).to match('..a/b')
    expect(PathSpec.new('/b')).not_to match('a/../b')
  end

  it 'still matches the root directory and absolute paths' do
    expect(PathSpec.new('**')).to match('./')
    expect(PathSpec.new('x')).to match('//x')
    expect(PathSpec.new('x')).to match('/./x')
  end

  it 'accepts frozen and binary paths' do
    expect(subject).to match("./src//\xFF.o".b.freeze)
  end

  it 'does not raise on invalid UTF-8 when there are no specs' do
    expect(PathSpec.new).not_to match(".//\xFF")
  end

  it 'gives regex specs the path as written' do
    expect(PathSpec.new('^\./a//b$', :regex)).to match('./a//b')
  end
end
