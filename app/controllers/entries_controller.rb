class EntriesController < ApplicationController
  before_action :authenticate_user!

  def index
    @entries = current_user.entries.order(created_at: :desc)
  end
end
