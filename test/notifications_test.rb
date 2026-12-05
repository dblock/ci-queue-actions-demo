# frozen_string_literal: true

require_relative 'test_helper'

class NotificationsTest < Minitest::Test
  include Work

  def test_notifications_1
    work 3
  end

  def test_notifications_2
    work 5
  end

  def test_notifications_3
    work 2
  end

  def test_notifications_4
    work 4
  end

  def test_notifications_5
    work 1
  end
end
