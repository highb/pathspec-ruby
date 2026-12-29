# frozen_string_literal: true

require 'spec_helper'
require 'pathspec'

describe PathSpec::RegexSpec do
  describe 'does nothing for an empty pattern' do
    subject { PathSpec::RegexSpec.new '' }
    it { is_expected.to_not match 'foo.tmp' }
    it { is_expected.to_not match '' }
    it { is_expected.to_not be_inclusive }
    it { is_expected.to have_attributes(regex: nil, to_s: nil) }
  end

  # Spaces are a valid regex. PathSpec#add strips them, but RegexSpec doesn't.
  describe 'matches spaces literally' do
    subject { PathSpec::RegexSpec.new '   ' }
    it { is_expected.to match 'a   b' }
    it { is_expected.to_not match 'ab' }
  end

  describe 'blank lines' do
    {
      'between patterns' => "foo\n\nbar\n",
      'at the end' => "foo\nbar\n\n",
      'with Windows line endings' => "foo\r\n\r\nbar\r\n",
      'containing whitespace' => "foo\n \t\nbar\n",
      'in an array' => %W[foo\n \n bar\n]
    }.each do |description, lines|
      it "are ignored #{description}" do
        spec = PathSpec.from_lines(lines, :regex)

        expect(spec.match('foo')).to be true
        expect(spec.match('bar')).to be true
        expect(spec.match('zzz')).to be false
      end
    end

    it 'leave the spec empty when there is nothing else' do
      expect(PathSpec.new("\n\n", :regex)).to be_empty
    end
  end
end
