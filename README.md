# Glassblowing Studio Kiln Firing Schedule

A blockchain-based artistic production platform for coordinating kiln usage, managing annealing schedules, and tracking artwork completion in glassblowing studios. This smart contract system ensures efficient equipment scheduling, safety compliance, and transparent artwork production tracking.

## Overview

The Glassblowing Studio Kiln Firing Schedule platform provides a decentralized solution for glass artists and studios to manage kiln operations, coordinate annealing cycles, track artwork progress, and maintain equipment safety. All scheduling and production data is recorded on-chain for transparency and accountability.

## Key Features

### Kiln Firing Scheduling
- Reserve kiln time slots with specific firing profiles
- Manage multiple kilns across studio facilities
- Track firing temperatures and ramp rates
- Prevent scheduling conflicts and overbooking
- Record firing durations and energy consumption

### Annealing Cycle Management
- Configure custom annealing schedules per artwork type
- Monitor cooling rates and hold temperatures
- Track multi-phase annealing processes
- Ensure proper stress relief for glass pieces
- Validate safety parameters automatically

### Artwork Progress Tracking
- Document artwork from creation through completion
- Record glass types, colors, and techniques used
- Track pieces through firing and annealing stages
- Link multiple artworks to single firing sessions
- Maintain provenance and production history

### Studio Access Coordination
- Schedule artist access to kilns and equipment
- Manage shared studio resources efficiently
- Track equipment usage by artist or team
- Coordinate collaborative projects
- Enforce studio policies and time limits

### Equipment Safety
- Log kiln inspections and maintenance
- Track equipment operational hours
- Alert on safety parameter violations
- Document emergency shutdowns
- Maintain compliance records for insurance

## Smart Contract Architecture

The platform is built on the Stacks blockchain using Clarity smart contracts, ensuring:
- **Immutable Records**: All firing schedules and artwork data permanently recorded
- **Transparency**: Artists can verify kiln availability and usage
- **Automation**: Smart contracts enforce scheduling rules and safety checks
- **Data Integrity**: Cryptographic validation prevents tampering with production records

## Use Cases

### Independent Glass Artists
- Book kiln time for personal projects
- Track production costs per artwork
- Maintain portfolio with verified production dates
- Share kiln resources with other artists

### Glass Studios & Schools
- Coordinate equipment access across multiple users
- Maintain safety compliance documentation
- Optimize kiln utilization and energy costs
- Track student progress and artwork completion

### Gallery Representation
- Verify artwork production authenticity
- Document artist techniques and materials
- Provide collectors with transparent provenance
- Coordinate exhibition production schedules

### Production Studios
- Manage high-volume firing schedules
- Track batch productions efficiently
- Optimize annealing cycles for throughput
- Maintain quality control records

## Technical Benefits

- **Decentralized Scheduling**: No single point of failure
- **Audit Trail**: Complete history of all kiln operations
- **Access Control**: Role-based permissions for studio staff and artists
- **Integration Ready**: APIs for kiln controllers and studio management systems

## Getting Started

This project uses Clarinet for Clarity smart contract development.

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for deployment

### Installation
```bash
# Clone the repository
git clone https://github.com/adeyemiyomi957/Glassblowing-studio-kiln-firing-schedule.git

# Navigate to project directory
cd Glassblowing-studio-kiln-firing-schedule

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Development
```bash
# Run contract tests
clarinet test

# Start local development environment
clarinet integrate
```

## Project Structure
```
├── contracts/          # Clarity smart contracts
├── tests/             # Contract test files
├── settings/          # Network configuration
└── Clarinet.toml      # Project configuration
```

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

MIT License

## Contact

For questions or support, please open an issue in the GitHub repository.
