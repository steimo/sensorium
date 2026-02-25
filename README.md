# Sensorium

> "The extension of any one sense alters the way we think and act — the way we perceive the world. When these ratios change, men change."
> — Marshall McLuhan

Sensorium is a personal tracking app inspired by Marshall McLuhan's concept of media as extensions of the human senses. The idea is that everything we do — reading, watching, listening, exercising, meditating — extends or stimulates one or more of our senses. By logging these activities you can see which senses you are nurturing and which you may be neglecting.

## Core Concepts

**Senses** represent the five human senses (sight, smell, touch, taste, and hearing). Each user can define up to five senses and assign them a name, description, and colour.

**Extensions** are the activities or media that extend your senses — a book, a film, a walk in the park, a meal, a piece of music. Each extension can impact one or more senses, with one sense designated as primary.

**Impacts** describe the relationship between an extension and the senses it stimulates. An impact can be marked as primary to indicate which sense an extension engages most strongly.

**Activities** are individual logged sessions — a record that you engaged with a particular extension on a given day for a given duration. Activities let you track how much time you are spending engaging each sense over time.

## Technical Details

### Requirements

- Ruby 3.4.2 (see `.ruby-version`)
- Node.js 24.11.1 (see `.node-version`)
- Yarn

### Database

SQLite is used for all environments. Database files are stored in the `storage/` directory:

| Environment | File |
|-------------|------|
| Development | `storage/development.sqlite3` |
| Test        | `storage/test.sqlite3` |
| Production  | `storage/production.sqlite3` (+ separate files for cache, queue and cable) |

### Getting Started

```bash
# Install Ruby and JavaScript dependencies
bundle install
yarn install

# Set up the database
bin/rails db:create db:migrate

# Start the development server (Rails + JS build + Tailwind watcher)
bin/dev
```

The app will be available at http://localhost:3000.

### Running Tests

```bash
bin/rails test
bin/rails test:system
```

### Deployment

The app is deployed as a Docker container using [Kamal](https://kamal-deploy.org). SQLite database files are persisted via a Docker volume (`sensorium_storage`).

```bash
bin/kamal deploy
```

### Notes

- IBM Carbon components emit telemetry. Set `IBM_TELEMETRY_DISABLED=true` and `OTEL_SDK_DISABLED=true` to disable it.

