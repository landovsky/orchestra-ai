# **Orchestra.ai: AI Agent Orchestrator**

### **The Problem**

AI coding assistants (like Cursor) are powerful but create a frustrating workflow:

1. **Awkward Wait Times:** Assistants take 30-60 seconds to complete a task. This is "dead time" for a developer—too short to switch context, but long enough to break focus and flow.
2. **Poor Quality on Large Tasks:** To avoid the constant waiting, developers are tempted to give the AI large, complex tasks. The AI agents aren't good at this; they "create a mess" and produce low-quality code.
3. **Low AI Utilization:** Because the tool requires constant supervision, developers treat it as an "attended tool." This limits its use to maybe an hour a day, leaving a powerful resource sitting idle.

### **Solution**

Orchestra.ai transforms AI assistants from an **attended tool** into an **unattended workhorse**.

It's an orchestration layer that lets a developer assign large "Epics" (big assignments) and then walk away. Orchestra.ai intelligently breaks that Epic down into a sequence of smaller, well-defined tasks that AI agents *can* successfully execute.

It then runs that task sequence autonomously, handling the workflow from start to finish. It can manage multiple Epics at once, turning your AI assistant into a true automated team member.

### **Core Value**

* **For Developers:** Stop babysitting your AI. Give it a large "Epic" and get back 2-3 hours of *uninterrupted* focus time for architecture, code reviews, or strategic planning.
* **For Quality:** By breaking work into "right-sized" tasks, the AI produces higher-quality, more accurate code instead of a "mess."
* **For Utilization:** Orchestra.ai maximizes the time your AI is doing useful work. It turns an assistant you use for one hour a day into a workhorse that can run 8+ hours a day, completing work in the background.

---

## **Technology Stack**

### Backend
- **Ruby** 3.4.6
- **Rails** 8.1
- **PostgreSQL** - Primary database
- **Redis** - Caching and job queue
- **Sidekiq** - Background job processing
- **Active Interaction** - Business logic layer

### Frontend
- **Hotwire** (Turbo + Stimulus)
- **TailwindCSS** 4.1 - Styling
- **ViewComponent** - Component-based UI
- **esbuild** - JavaScript bundling

### Third-Party Services
- **GitHub API** (via Octokit) - Repository management and PR automation
- **Cursor API** - AI agent orchestration
- **OpenAI** - LLM for task generation
- **Sentry** - Error tracking
- **PostHog** - Analytics

---

## **Getting Started**

### Prerequisites
- Ruby 3.4.6
- PostgreSQL 14+
- Redis 5+
- Node.js 18+
- GitHub account with API access
- Cursor API credentials

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-org/orchestra-ai.git
   cd orchestra-ai
   ```

2. **Install dependencies**
   ```bash
   bundle install
   yarn install
   ```

3. **Setup database**
   ```bash
   rails db:create
   rails db:migrate
   rails db:seed
   ```

4. **Configure environment variables**
   
   Copy the example environment file and configure your credentials:
   ```bash
   cp .env.example .env
   ```
   
   Required variables:
   - `GITHUB_TOKEN` - GitHub personal access token
   - `CURSOR_API_KEY` - Cursor API key
   - `OPENAI_API_KEY` - OpenAI API key
   - `DATABASE_URL` - PostgreSQL connection string
   - `REDIS_URL` - Redis connection string

5. **Start the development server**
   ```bash
   bin/dev
   ```

   This starts:
   - Rails server on `http://localhost:3000`
   - Sidekiq for background jobs
   - Asset compilation (CSS/JS)

### Docker Setup (Alternative)

```bash
docker-compose up -d
docker-compose run web rails db:setup
```

---

## **Architecture Overview**

Orchestra.ai follows a clean architecture pattern with clear separation of concerns:

### Core Models
- **User** - Authentication and ownership
- **Repository** - GitHub repository configuration
- **Credential** - Encrypted API keys for external services
- **Epic** - Large feature request broken into tasks
- **Task** - Individual atomic work units executed by AI agents

### Workflow
1. **Epic Creation** - User submits a large feature request
2. **Task Generation** - LLM breaks the epic into sequential tasks
3. **Task Execution** - Each task is sent to Cursor Agent API
4. **PR Management** - Agents create PRs automatically
5. **Auto-merge** - PRs are reviewed and merged sequentially
6. **Progress Tracking** - Real-time updates via Turbo Streams

### Key Components
- **Interactions** (`app/domains/`) - All business logic
- **Jobs** (`app/jobs/`) - Background processing
- **Services** (`lib/services/`) - External API integrations
- **ViewComponents** (`app/components/`) - Reusable UI components

For detailed architecture documentation, see:
- [Design Architecture](docs/design-architecture.md)
- [Project Background](docs/project-background.md)

---

## **Development**

### Running Tests
```bash
# Run all specs
bundle exec rspec

# Run specific test
bundle exec rspec spec/models/epic_spec.rb

# Run with coverage
COVERAGE=true bundle exec rspec
```

### Code Quality
```bash
# Run RuboCop linter
bundle exec rubocop

# Auto-fix issues
bundle exec rubocop -a

# Security audit
bundle exec brakeman
bundle exec bundler-audit
```

### Background Jobs
```bash
# Start Sidekiq
bundle exec sidekiq

# Monitor jobs
open http://localhost:3000/sidekiq
```

### Database
```bash
# Create migration
rails generate migration AddFieldToModel

# Reset database
rails db:reset

# Console with models loaded
rails console
```

---

## **Deployment**

Orchestra.ai is configured for deployment with Kamal:

```bash
# Setup production environment
kamal setup

# Deploy updates
kamal deploy

# Check status
kamal app details
```

See `config/deploy.yml` for deployment configuration.

---

## **Documentation**

- [Cursor API Documentation](docs/cursor-api-docs.md)
- [Implementation Tasks](docs/implementation-tasks.md)
- [Master Agent Specification](docs/master-agent-spec/)

---

## **Contributing**

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## **License**

This project is licensed under the terms specified in the [LICENSE](LICENSE) file.

---

## **Support**

For questions, issues, or feature requests:
- Open an [Issue](https://github.com/your-org/orchestra-ai/issues)
- Contact: support@orchestra.ai

---

**Built with ❤️ to help developers focus on what matters most**