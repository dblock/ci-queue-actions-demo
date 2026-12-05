# frozen_string_literal: true

# specbandit 1.4.0 calls IO#ready?, which io-wait no longer defines on Ruby 4.0.
class IO
  def ready?
    !wait_readable(0).nil?
  end
end
