require "openai"

module Openai
  class TravelCurator
    TRIP_TYPES = {
      "romantic" => "romantic getaway",
      "cultural" => "cultural exploration",
      "adventure" => "adventure trip",
      "backpacker" => "budget backpacking",
      "luxury" => "luxury experience"
    }.freeze

    def initialize(params)
      @destination = params[:destination]
      @days = params[:days]
      @budget = params[:budget]
      @trip_type = params[:trip_type]
    end

    def call
      response = client.chat(
        parameters: {
          model: "gpt-4o-mini",
          messages: [
            { role: "system", content: system_prompt },
            { role: "user", content: user_prompt }
          ],
          temperature: 0.7,
          max_tokens: 4000
        }
      )

      content = response.dig("choices", 0, "message", "content")
      markdown_to_html(content)
    rescue StandardError => e
      Rails.logger.error("OpenAI API Error: #{e.message}")
      error_html(e.message)
    end

    private

    def client
      @client ||= OpenAI::Client.new(access_token: ENV["OPENAI_API_KEY"])
    end

    def system_prompt
      <<~PROMPT
        You are a world-class travel expert and itinerary planner with extensive knowledge of destinations worldwide.
        You create detailed, practical, and inspiring travel itineraries.
        Always respond in English with well-structured, actionable advice.
        Use markdown formatting for better readability.
      PROMPT
    end

    def user_prompt
      trip_style = TRIP_TYPES[@trip_type] || @trip_type

      <<~PROMPT
        Create a comprehensive travel itinerary based on the following parameters:

        **Destination:** #{@destination}
        **Duration:** #{@days} days
        **Budget:** #{@budget}
        **Trip Style:** #{trip_style}

        Please provide the itinerary in the following format (use exact markdown headers):

        # Trip Overview

        A brief, exciting summary of what this trip offers (2-3 sentences).

        # Day-by-Day Itinerary

        ## Day 1: [Day Title]
        - **Morning:** Activity details
        - **Afternoon:** Activity details
        - **Evening:** Activity details
        - **Food tip:** Restaurant or dish recommendation

        ## Day 2: [Day Title]
        (Continue for all #{@days} days...)

        # Must-See Attractions

        List the top attractions that cannot be missed, with brief descriptions.

        # Hidden Gems

        Local secrets and lesser-known spots that offer authentic experiences. Explain why each is worth visiting.

        # Budget Breakdown

        | Category | Estimated Cost (Local) | Estimated Cost (USD) |
        |----------|----------------------|---------------------|
        | Accommodation | ... | ... |
        | Food & Dining | ... | ... |
        | Transportation | ... | ... |
        | Activities & Tours | ... | ... |
        | **Total Estimated** | ... | ... |

        # Suggested Map

        Provide a Google Maps link with the main points of interest.

        # Pro Tips

        Essential tips about the destination (weather, local customs, currency, safety, best time to visit, etc.)
      PROMPT
    end

    def markdown_to_html(content)
      return empty_response_html if content.blank?

      renderer = Redcarpet::Render::HTML.new(
        hard_wrap: true,
        link_attributes: { target: "_blank", rel: "noopener noreferrer" }
      )

      markdown = Redcarpet::Markdown.new(
        renderer,
        autolink: true,
        tables: true,
        fenced_code_blocks: true,
        strikethrough: true,
        highlight: true,
        no_intra_emphasis: true
      )

      markdown.render(content).html_safe
    end

    def empty_response_html
      <<~HTML.html_safe
        <div class="text-center py-8">
          <p class="text-slate-400 text-lg">No itinerary was generated. Please try again.</p>
        </div>
      HTML
    end

    def error_html(message)
      <<~HTML.html_safe
        <div class="text-center py-8">
          <div class="inline-flex items-center justify-center w-16 h-16 rounded-full bg-red-500/20 mb-4">
            <svg class="w-8 h-8 text-red-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"/>
            </svg>
          </div>
          <h3 class="text-xl font-semibold text-white mb-2">Oops! Something went wrong</h3>
          <p class="text-slate-400">#{message}</p>
          <p class="text-slate-500 text-sm mt-2">Please check your API key and try again.</p>
        </div>
      HTML
    end
  end
end
