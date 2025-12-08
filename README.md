# AI Travel Curator

A Ruby on Rails application that generates personalized travel itineraries using artificial intelligence.

## About

AI Travel Curator is an AI-powered travel planning tool that creates detailed trip itineraries based on user preferences. Users provide their destination, trip duration, budget, and travel style, and the application generates a comprehensive travel plan including day-by-day schedules, must-see attractions, hidden gems, and budget estimates.

This project was built as part of a hackathon to explore AI integration in web applications.

## Technologies

- Ruby on Rails 8
- Hotwire (Turbo + Stimulus)
- Tailwind CSS
- OpenAI API (GPT-4o-mini)
- PostgreSQL

## Setup

```bash
bundle install
yarn install
rails db:create db:migrate
```

Set your OpenAI API key:

```bash
export OPENAI_API_KEY=your_api_key_here
```

Run the application:

```bash
bin/dev
```

Access at http://localhost:3000
