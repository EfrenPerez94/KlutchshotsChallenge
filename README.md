# KlutchShots

The following project is part of an assignment for iOS developers. It is intended to evaluate:

- Code / project organization  
- Swift fundamentals (Swift Concurrency, Combine, SwiftUI)  
- Architecture and design (MVVM + SwiftUI)  
- Error handling & retry  
- Caching 
- File Manager for downloads 

---
## Requirements

- **Xcode** 16.x or later  
- **iOS** 17.0+ (Deployment Target configurable)  
  
---
## App Architecture

**MVVM**

---
## Design Patterns Used

- **Dependency Injection**
- **Facade**
- **Observer**: SwiftUI/Combine observation

---
## Key Technical Decisions

- **Async/Await for networking**
- **Centralized error model**
- **`URLSession` + `URLCache` over third-party networking**
- **Centralized error model**


---
## Unit Tests
- HTTPClientTests: request execution and error mapping.

---
## Contributing
Please follow standard GitHub guidelines when contributing:
- [Git Contributing Guidelines](https://github.com/wizeline/wize-docs/blob/master/development/git-contributing-guidelines.md)


THANKS FOR READING :)
