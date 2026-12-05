# frozen_string_literal: true

require 'minitest/autorun'
require 'parallel_tests/ci/minitest'

# Stands in for a test that takes a while: the suite is fake, and only its timing matters.
module Work
  def work(seconds)
    sleep seconds
    assert true
  end
end
