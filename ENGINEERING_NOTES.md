# 1. Architecture Decision and Tradeoffs

#### Architecture Decision

- Flutter & Dart: Proficient experience used for cross-platform mobile development.  
- Provider State Management: Manages application state without introducing unnecessary complexity.  
- MVVM: Keeps business logic separate from UI components.  
- Repository Pattern: Separates data access from the presentation layer, making it easier to replace the mock backend with a real API.  
- Hive: Stores previously retrieved campaign data for offline access.  
- Mock Data Source: Simulates backend responses because a real backend is outside the assessment scope.  

#### Trade-Off

- ***Provider state management*** was selected because the application has a relatively straightforward state flow. It avoids introducing unnecessary complexity while keeping business logic outside the widgets. As the application grows, multiple independent state flows and more complex asynchronous operations may require a more structured approach such as ***BLoC***.  
- The application caches campaign records ***locally*** so previously loaded information can remain accessible when the network is unavailable. However, cached information may become outdated. The UI should communicate whether the displayed information is ***latest or retrieved*** from local storage.  
- A ***mock data source*** is used to simulate campaign monitoring responses. It demonstrates the mobile application's data flow but does not ***validate actual*** backend performance, network delay, authentication, or integration with notification providers.

# 2. How the system scales

- For the mobile application, campaign statistics should be retrieved as aggregated data rather than downloading millions of individual notification records. Pagination, filtering, caching, and efficient API requests can help maintain performance as the number of campaigns grows.  

# 3. Failure scenarios considered

- API unavailable: Log the error and use previously cached campaign data with display indication data may be outdated.  
- No internet connection: Allow users to view cached information and indicate that no network connection.  
- External notification provider unavailable: Backend workers should retry failed requests using exponential backoff and controlled retry limits.  
- Duplicate alerts: Use alert deduplication to avoid repeatedly notifying users about the same issue and prevent incorrect data.  

# 4. Known limitations

- Mock backend: Campaign data is simulated locally. There is no real backend API or notification processing infrastructure.  
- Simulated refresh: Refreshing retrieves mock data rather than actual live campaign statistics.  
- No real-time synchronization: The application does not implement WebSockets or server-sent events.  
- Local caching: Hive stores previously retrieved campaign information, but cached data can become stale.  
- No actual notification delivery: The preview screen demonstrates notification appearance but does not send real Email, SMS, or Push notifications.  
- Limited security implementation: authentication, token management, and certificate pinning are outside the current scope.  

# 5. What would change in production

- Replace the mock data source with real REST APIs using Dio.  
- Implement authentication, secure token storage, and automatic token refresh.  
- Use Firebase Cloud Messaging or another push service to deliver alerts to mobile users.  
- Add real-time campaign updates where required.  
- Implement proper error logging, performance monitoring, and crash reporting.
- Add unit, widget, integration, and API contract tests.
- Set up CI/CD pipelines for automated testing and application deployment.  

# 6. What parts used AI assistance

- The architecture decision and system design is brainstorm together with AI to get the best outcome for the implementation. While in development, mock data and basic UI is generate by UI to speed up the development.  