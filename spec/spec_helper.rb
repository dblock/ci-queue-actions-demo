# frozen_string_literal: true

# Stands in for a test that takes a while: the suite is fake, and only its timing matters.
module Work
  def work(seconds)
    sleep seconds
  end
end

RSpec.configure { |config| config.include Work }
