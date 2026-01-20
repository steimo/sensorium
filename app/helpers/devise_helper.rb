module DeviseHelper
  def devise_page_title
    titles = {
      "sessions#new" => "Sign In",
      "sessions#create" => "Sign In",
      "registrations#new" => "Sign Up",
      "registrations#create" => "Sign Up",
      "registrations#edit" => "Edit Account",
      "passwords#new" => "Forgot Password",
      "passwords#edit" => "Reset Password"
    }

    route_key = "#{controller_name}##{action_name}"
    titles[route_key] || action_name.titleize
  end
end
