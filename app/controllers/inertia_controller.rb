# frozen_string_literal: true

class InertiaController < ApplicationController
  inertia_share signedIn: -> { account_signed_in? }
end
