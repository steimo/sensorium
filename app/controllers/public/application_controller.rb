module Public
  class ApplicationController < ApplicationController
    skip_before_action :authenticate_user!

    layout "public"
  end
end
