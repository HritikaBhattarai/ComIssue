
class Api::V1::HealthController < Api::BaseController # defines our vers 1 health controller and <api :: base used to inherit from existing api base controller

  def show#defines the action that handles the req
    render json: { #sends a json response to client
      message: "ComIssue API is working!",
      status: "success"
    }
  end
end
