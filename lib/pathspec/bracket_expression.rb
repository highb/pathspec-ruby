# frozen_string_literal: true

require 'strscan'

class PathSpec
  # Translates the bracket expressions in a glob, such as "[!a-z_]", to regular
  # expressions, following Git's rules.
  module BracketExpression
    # Git's character classes only contain ASCII characters.
    CLASSES = {
      'alnum' => '[a-zA-Z0-9]',
      'alpha' => '[a-zA-Z]',
      'blank' => '[ \t]',
      'cntrl' => '[\x00-\x1f\x7f]',
      'digit' => '[0-9]',
      'graph' => '[!-~]',
      'lower' => '[a-z]',
      'print' => '[ -~]',
      'punct' => '[!-/:-@\[-`{-~]',
      'space' => '[ \t\n\r]',
      'upper' => '[A-Z]',
      'xdigit' => '[0-9a-fA-F]'
    }.freeze

    # *glob* is the text after the opening bracket. Returns the regular
    # expression and the number of characters used, or nil if the bracket is
    # never closed.
    def self.translate(glob)
      scanner = StringScanner.new(glob)
      negated = scanner.skip(/[!^]/)
      items = []

      # A closing bracket in first position is a literal.
      while items.empty? || !scanner.skip(/\]/)
        if scanner.skip(/\[:([^\]]*):\]/)
          items << CLASSES[scanner[1]]
        elsif scanner.skip(/\\?(.)(?:-(?!\])\\?(.))?/m)
          items << range(scanner[1], scanner[2])
        else
          return nil
        end
      end

      # The items are kept separate because Ruby warns if they overlap in a
      # single set. As in Git, a bracket never matches a slash, and an unknown
      # class makes the pattern match nothing.
      regex = "(?#{negated ? '!' : '='}#{items.join('|')})[^/]"
      [items.all? ? regex : '(?!)', scanner.charpos]
    end

    # Git matches only the first character of a reversed range.
    def self.range(first, last)
      last = last && last > first ? "-#{Regexp.escape(last)}" : ''
      "[#{Regexp.escape(first)}#{last}]"
    end
    private_class_method :range
  end
end
