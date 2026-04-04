# DeepFlash – Agent Instructions

## Project Overview
**DeepFlash** is a custom iOS flashcard app built with Swift. The architecture is designed to be extensible: flashcard models are pluggable, allowing new card types (media, drill-down layers, etc.) to be registered via a central configuration map without touching core rendering or navigation logic.

---

## Architecture: MVVM
```
Model     → Pure data structs/classes, no UIKit/SwiftUI
ViewModel → Owns business logic, exposes @Published state, never imports UIKit
View      → SwiftUI views only, zero business logic, binds to ViewModel
Service   → Protocol-based, injected into ViewModels
```

**Rules:**
- ViewModels are `ObservableObject` with `@Published` properties
- Views only call ViewModel methods — no direct model mutation in views
- Services are always defined as protocols first, then implemented
- No singletons except the DI container/registry

---

## Flashcard Model Architecture

### Core Protocol
```swift
protocol FlashcardModel: Identifiable, Codable {
    var id: UUID { get }
    var cardType: FlashcardType { get }
    var metadata: CardMetadata { get }
}

struct CardMetadata: Codable {
    var tags: [String]
    var createdAt: Date
    var difficulty: DifficultyLevel
}

enum DifficultyLevel: String, Codable {
    case easy, medium, hard
}
```

### Pluggable Type Registry

All card types are registered in `FlashcardTypeRegistry`. **This is the single place to add new card types.**
```swift
final class FlashcardTypeRegistry {
    static let shared = FlashcardTypeRegistry()

    private var registry: [FlashcardType: any CardRenderer.Type] = [
        .basicQA:      BasicQACardRenderer.self,
        .imageCard:    ImageCardRenderer.self,     // future
        .videoCard:    VideoCardRenderer.self,     // future
        .layeredDrill: LayeredDrillRenderer.self,  // future
    ]

    func register(_ renderer: any CardRenderer.Type, for type: FlashcardType) {
        registry[type] = renderer
    }

    func renderer(for type: FlashcardType) -> (any CardRenderer.Type)? {
        registry[type]
    }
}
```

### Adding a New Card Type — Checklist

1. Add a case to `FlashcardType` enum
2. Create `struct MyNewCardModel: FlashcardModel`
3. Create `MyNewCardRenderer: CardRenderer`
4. Register in `FlashcardTypeRegistry`
5. Add unit tests for model and renderer
6. Add a mock conformance for testing

---

## Current Card Types
```swift
enum FlashcardType: String, Codable, CaseIterable {
    case basicQA       // ✅ implemented
    case imageCard     // 🔜 future
    case videoCard     // 🔜 future
    case layeredDrill  // 🔜 future (drill-down layers)
}

struct BasicQACard: FlashcardModel {
    let id: UUID
    let cardType: FlashcardType = .basicQA
    var metadata: CardMetadata
    var question: String
    var answer: String
}
```

**Layered/Drill-Down (future shape — do not implement yet):**
```swift
struct LayeredDrillCard: FlashcardModel {
    var layers: [BasicQACard]   // each layer is a sub-question
}
```

---

## Dependency Injection

Use constructor injection for all ViewModels.

### Service Protocols
```swift
protocol FlashcardServiceProtocol {
    func fetchDecks() async throws -> [Deck]
    func saveDeck(_ deck: Deck) async throws
    func deleteCard(id: UUID) async throws
}

protocol StudySessionServiceProtocol {
    func startSession(deckID: UUID) -> StudySession
    func recordResult(cardID: UUID, correct: Bool)
}
```

### Mock (test target + previews)
```swift
final class MockFlashcardService: FlashcardServiceProtocol {
    var stubbedDecks: [Deck] = []
    var shouldThrow = false

    func fetchDecks() async throws -> [Deck] {
        if shouldThrow { throw AppError.networkFailure }
        return stubbedDecks
    }
}
```

### ViewModel Pattern
```swift
final class DeckListViewModel: ObservableObject {
    @Published var decks: [Deck] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service: FlashcardServiceProtocol

    init(service: FlashcardServiceProtocol = FlashcardService()) {
        self.service = service
    }

    @MainActor
    func loadDecks() async {
        isLoading = true
        defer { isLoading = false }
        do {
            decks = try await service.fetchDecks()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
```

### SwiftUI Preview Pattern
```swift
#Preview {
    DeckListView(viewModel: DeckListViewModel(service: MockFlashcardService()))
}
```

---

## Unit Testing Standards

- Every ViewModel **must** have a corresponding `*Tests.swift` file
- Every service protocol **must** have a `Mock*` in the test target
- Mirror source structure: `Features/Decks/DeckListViewModel.swift` → `Tests/Decks/DeckListViewModelTests.swift`
- Use `static .mock()` factory methods on models

### ViewModel Test Template
```swift
@MainActor
final class DeckListViewModelTests: XCTestCase {
    var sut: DeckListViewModel!
    var mockService: MockFlashcardService!

    override func setUp() {
        super.setUp()
        mockService = MockFlashcardService()
        sut = DeckListViewModel(service: mockService)
    }

    override func tearDown() {
        sut = nil
        mockService = nil
        super.tearDown()
    }

    func test_loadDecks_success_populatesDecks() async {
        mockService.stubbedDecks = [Deck.mock()]
        await sut.loadDecks()
        XCTAssertEqual(sut.decks.count, 1)
        XCTAssertFalse(sut.isLoading)
    }

    func test_loadDecks_failure_setsErrorMessage() async {
        mockService.shouldThrow = true
        await sut.loadDecks()
        XCTAssertNotNil(sut.errorMessage)
        XCTAssertTrue(sut.decks.isEmpty)
    }
}
```

---

## Folder Structure
```
DeepFlash/
├── App/
│   └── DeepFlashApp.swift
├── Core/
│   ├── Models/
│   │   ├── FlashcardModel.swift        # core protocol
│   │   ├── FlashcardType.swift         # enum of all card types
│   │   ├── BasicQACard.swift
│   │   └── CardMetadata.swift
│   ├── Registry/
│   │   ├── FlashcardTypeRegistry.swift # THE pluggable map
│   │   └── CardRenderer.swift          # renderer protocol
│   └── Errors/
│       └── AppError.swift
├── Services/
│   ├── Protocols/
│   │   ├── FlashcardServiceProtocol.swift
│   │   └── StudySessionServiceProtocol.swift
│   └── Live/
│       ├── FlashcardService.swift
│       └── StudySessionService.swift
├── Features/
│   ├── Decks/
│   │   ├── DeckListView.swift
│   │   ├── DeckListViewModel.swift
│   │   └── DeckDetailView.swift
│   ├── Study/
│   │   ├── StudyView.swift
│   │   ├── StudyViewModel.swift
│   │   └── CardRenderers/
│   │       └── BasicQACardRenderer.swift
│   └── Settings/
└── Resources/

DeepFlashTests/
├── Mocks/
│   ├── MockFlashcardService.swift
│   └── MockStudySessionService.swift
├── Helpers/
│   └── Model+Mock.swift
├── Decks/
│   └── DeckListViewModelTests.swift
├── Study/
│   └── StudyViewModelTests.swift
└── Registry/
    └── FlashcardTypeRegistryTests.swift
```

---

## Code Style

- Swift 5.9+, iOS 17+ minimum
- `async/await` for all async work — no Combine unless already present
- `@MainActor` on ViewModels or on published-state-mutating methods
- Typed `enum AppError: Error` per feature domain — no raw string errors
- No force unwraps (`!`) except in tests with a clear intent comment
- Model fields use `let` unless mutation is explicitly required

---

## New Feature Workflow

1. Define the model in `Core/Models/`
2. Add `FlashcardType` case + register renderer in `FlashcardTypeRegistry`
3. Define service protocol in `Services/Protocols/`
4. Implement mock in `DeepFlashTests/Mocks/`
5. Write ViewModel tests first (TDD preferred)
6. Implement ViewModel with injected service
7. Build View — zero logic, binds to ViewModel only
8. Add `#Preview` with mock service

---

## Do Not

- Add business logic to SwiftUI Views
- Hardcode card types in rendering logic — always route through the registry
- Use `UserDefaults` directly — wrap in a service protocol
- Skip unit tests for ViewModels
- Use `@EnvironmentObject` as a substitute for constructor injection
