# Sensorium

> "The extension of any one sense alters the way we think and act — the way we perceive the world. When these ratios
> change, men change."
> — Marshall McLuhan

Sensorium is a personal app inspired by Marshall McLuhan ideas.

## Core Concepts

**Senses** represent the five human senses (sight, smell, touch, taste, and hearing). Each user can define up to five
senses and assign them a name, description, and color.

**Extensions** are the technologies or media that extend your senses — a book, a film, a car, etc. Each
extension can impact one or more senses, with one sense designated as primary.

**Impacts** describe the relationship between an extension and the senses it stimulates.

**Activities** are individual logged sessions — a record that you engaged with a particular extension on a given day for
a given duration.

## Technical Details

### Requirements

- Ruby 3.4.2 (see `.ruby-version`)
- Node.js 24.11.1 (see `.node-version`)
- Yarn

### Database

SQLite is used for all environments. Database files are stored in the `storage/` directory:

| Environment | File                                                                       |
|-------------|----------------------------------------------------------------------------|
| Development | `storage/development.sqlite3`                                              |
| Test        | `storage/test.sqlite3`                                                     |
| Production  | `storage/production.sqlite3` (+ separate files for cache, queue and cable) |

### Installation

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
