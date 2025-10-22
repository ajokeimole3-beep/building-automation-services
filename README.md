# Building Automation Services

A Clarity smart contract for managing building automation systems including equipment registration, program scheduling, and maintenance tracking. Designed for building automation contractors who need to coordinate multiple systems across commercial facilities.

## How It Works

Equipment operators register HVAC units, lighting controls, security systems, and other automation equipment with detailed manufacturer and model information. Each piece of equipment gets tracked with its installation date and current operational status. Operators create automation programs that define scheduling rules and control parameters for their equipment.

Maintenance schedules are set up with specific frequencies measured in days - the contract automatically calculates when the next service is due based on the last completed maintenance. Technicians record their work which updates the schedule and pushes out the next service date. Program activation can be toggled on/off without deleting the configuration.

## Implementation Details  

Leverages composite map keys for maintenance schedules, allowing multiple schedules per equipment. Status tracking uses string-ascii types for flexibility with equipment states. Built with principal-based permissions - only equipment operators can modify their equipment and programs, only assigned technicians can record maintenance completions.
