# Escape Room Game Master Scenario Timing

A decentralized entertainment facility platform built on the Stacks blockchain using Clarity smart contracts. This system manages escape room bookings, coordinates hint delivery, monitors team progress, and tracks puzzle completion rates to optimize the gaming experience.

## Overview

The Escape Room Game Master Scenario Timing platform provides a comprehensive solution for escape room facilities to manage game sessions, deliver timed hints, track team performance, and analyze completion metrics. By leveraging blockchain technology, the platform ensures transparent record-keeping, fair gameplay tracking, and data-driven scenario optimization.

## Features

### Core Functionality

- **Session Scheduling**: Book and manage escape room game sessions with team details
- **Team Progress Monitoring**: Real-time tracking of puzzle completion and team advancement
- **Timed Hint Delivery**: Coordinate hint distribution based on time elapsed and team requests
- **Completion Rate Tracking**: Analyze success rates and average completion times
- **Puzzle Difficulty Optimization**: Use historical data to balance challenge levels
- **Performance Analytics**: Comprehensive metrics for teams and scenarios

### Smart Contract Capabilities

- Schedule game sessions with team and scenario information
- Record puzzle completion timestamps
- Manage hint delivery with timing controls
- Track session outcomes (completed, failed, abandoned)
- Query team performance history
- Analyze scenario difficulty metrics
- Generate leaderboards and statistics

## Technical Architecture

### Built With

- **Blockchain**: Stacks (Bitcoin Layer 2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet

### Contract Structure

The platform consists of the following smart contract:

- `escape-room-coordinator.clar`: Main contract handling session scheduling, progress monitoring, hint coordination, and completion tracking

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)
- Stacks wallet for deployment

### Installation

1. Clone the repository:
```bash
git clone https://github.com/thonywin5/Escape-room-game-master-scenario-timing.git
cd Escape-room-game-master-scenario-timing
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Usage

### Scheduling a Game Session

Escape room operators can schedule sessions with team information, selected scenario, and booking details.

### Monitoring Progress

Game masters can track which puzzles teams have completed and monitor overall progress through the scenario.

### Delivering Hints

Timed hints can be delivered to teams based on elapsed time or upon team request, with all deliveries recorded on-chain.

### Tracking Completion

Session outcomes are recorded including completion status, total time, and hints used for future analysis.

## Data Models

### Game Session Record

- Unique session identifier
- Team name and size
- Scenario selection
- Start and end timestamps
- Completion status
- Total hints used
- Final completion time

### Hint Record

- Session identifier
- Hint number/sequence
- Delivery timestamp
- Time elapsed when delivered
- Requested vs automated

### Scenario Statistics

- Scenario identifier
- Total sessions played
- Completion rate
- Average completion time
- Average hints used
- Difficulty rating

## Security Considerations

- Only authorized game masters can schedule sessions
- Progress updates require valid session authentication
- Hint delivery restricted to active sessions
- All timing data is immutable once recorded
- Leaderboard data cannot be manipulated

## Development

### Running Tests

```bash
clarinet test
```

### Checking Contract Syntax

```bash
clarinet check
```

### Deploying to Testnet

```bash
clarinet deploy --testnet
```

## Roadmap

- [ ] Multi-location support for escape room chains
- [ ] Team communication integration
- [ ] Photo capture at completion milestones
- [ ] Dynamic pricing based on demand
- [ ] Loyalty rewards program
- [ ] Virtual reality escape room support

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License.

## Contact

For questions, suggestions, or support, please open an issue in the GitHub repository.

## Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Clarinet development team for smart contract tooling
- Escape room entertainment community for operational insights
