# frozen_string_literal: true

require_relative 'test_helper'

class PaymentsTest < Minitest::Test
  include Work

  def test_payments_1
    work 5
  end

  def test_payments_2
    work 4
  end

  def test_payments_3
    work 3
  end

  def test_payments_4
    work 2
  end

  def test_payments_5
    work 1
  end
end
