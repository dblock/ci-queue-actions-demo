# frozen_string_literal: true

require_relative 'test_helper'

class AccountsTest < Minitest::Test
  include Work

  def test_accounts_1
    work 2
  end

  def test_accounts_2
    work 3
  end

  def test_accounts_3
    work 4
  end

  def test_accounts_4
    work 5
  end

  def test_accounts_5
    work 1
  end
end
