# frozen_string_literal: true

require 'pathspec/spec'

class PathSpec
  # Simple regex-based spec
  class RegexSpec < Spec
    def initialize(pattern)
      # A blank pattern is a null-operation, as in GitIgnoreSpec. Compiling it
      # would give a regex that matches every path.
      return if pattern == ''

      @pattern = pattern.dup
      @regex = Regexp.compile pattern

      super
    end

    def inclusive?
      true unless @regex.nil?
    end

    def match(path)
      @regex&.match(path)
    end
  end
end
