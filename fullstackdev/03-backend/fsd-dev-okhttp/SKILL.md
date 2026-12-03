---
name: fsd-dev-okhttp
license: Apache-2.0
description: OkHttp 5.x HTTP client for Java/JVM 8+ and Android 5+. Use when making HTTP/HTTPS requests, building REST API clients, implementing connection pooling, response caching, request/response interceptors, certificate pinning, event monitoring, WebSocket connections, SSE consumption, or configuring TLS/cipher suites. Covers OkHttp 5.4.0 with HTTP/2, transparent GZIP, Fast Fallback (Happy Eyeballs), MockWebServer for testing, and GraalVM Native Image support.
---

# OkHttp 5.x Reference (v5.4.0)

OkHttp is an efficient HTTP client by default: HTTP/2 support, connection pooling, transparent GZIP, and response caching. It silently recovers from common connection problems and attempts alternate addresses when the first connect fails.

## Official Documentation Sources

All authoritative information is on the official OkHttp site:

| Topic | URL |
|-------|-----|
| **Overview** | https://square.github.io/okhttp/ |
| **Calls** | https://square.github.io/okhttp/features/calls/ |
| **Caching** | https://square.github.io/okhttp/features/caching/ |
| **Connections** | https://square.github.io/okhttp/features/connections/ |
| **Events** | https://square.github.io/okhttp/features/events/ |
| **HTTPS** | https://square.github.io/okhttp/features/https/ |
| **Interceptors** | https://square.github.io/okhttp/features/interceptors/ |
| **Recipes** | https://square.github.io/okhttp/recipes/ |
| **Security** | https://square.github.io/okhttp/security/ |
| **API Javadoc** | https://square.github.io/okhttp/5.x/okhttp/okhttp3/ |
| **MockWebServer** | https://square.github.io/okhttp/mockwebserver/ |
| **5.x Change Log** | https://square.github.io/okhttp/changelogs/changelog/ |
| **Maven Central** | https://central.sonatype.com/artifact/com.squareup.okhttp3/okhttp |
| **GitHub** | https://github.com/square/okhttp |

**RFC Standards followed by OkHttp:** HTTP Semantics RFC 9110 · Caching RFC 9111 · HTTP/1.1 RFC 9112 · HTTP/2 RFC 9113 · WebSockets RFC 6455 · SSE · Happy Eyeballs RFC 6555

## Capability Boundaries

### ✅ Strong Suits
1. HTTP/2 support — all requests to the same host share a socket
2. Connection pooling — reduces latency, automatic reuse
3. Transparent GZIP — shrinks download sizes automatically
4. Response caching — avoids network for repeat requests
5. Interceptors — monitor, rewrite, and retry calls (Application + Network layers)
6. Fast Fallback (Happy Eyeballs RFC 6555) — concurrent IPv4/IPv6 connection attempts
7. TLS 1.3, ALPN, certificate pinning
8. EventListener API — capture metrics on HTTP calls
9. MockWebServer — test HTTP/HTTPS/HTTP/2 clients
10. GraalVM Native Image support
11. Java 9 Modules support (5.2+)
12. BOM for dependency management

### ⚠️ Requirements
1. Java 8+ or Android 5.0+ (API level 21+)
2. Kotlin Multiplatform: Maven projects must use `okhttp-jvm` artifact (not `okhttp`)
3. Requires Okio and Kotlin stdlib (transitive dependencies)
4. For certificate pinning: server TLS admin coordination required

### ❌ Out of Scope (with alternatives)
1. GET with body — OkHttp does not allow GET with a body (use POST)
2. Custom cache implementations — Cache is not an interface (use interceptors for custom caching logic)
3. Highly invalid HTTP requests — OkHttp follows RFC strictly
4. Older Android (< 5.0) — use OkHttp 3.12.x branch for API 9+
5. Older Java (< 8) — use OkHttp 3.12.x branch for Java 7+

## When to Use This Skill

Use this skill when the user needs to:
- Make HTTP/HTTPS requests in Java or Android
- Build REST API clients with connection pooling
- Implement response caching
- Add request/response interceptors (logging, auth, compression)
- Configure TLS versions and cipher suites
- Pin certificates for security
- Monitor HTTP call performance with EventListener
- Test HTTP clients with MockWebServer
- Handle redirects, retries, and authentication challenges
- Use HTTP/2 multiplexing

## 5.x New Features (vs 4.x)

- **Kotlin Multiplatform** — Maven 必须用 `okhttp-jvm` 坐标（`okhttp` 为空壳）
- **Happy Eyeballs (RFC 6555)** — Fast Fallback 默认开启，IPv4/IPv6 并发择优
- **MockWebServer 3** — 新坐标 `mockwebserver3`，无 JUnit 4 依赖、不可变 API
- **GraalVM / JPMS / Virtual Threads** — Native Image 自动支持；5.2+ 有 `module-info.java`；Java 21 虚拟线程安全
- **5.2-5.4 增量** — Zstd 压缩（`okhttp-zstd`）、QUERY 方法、Call tags(5.3)、拦截器可覆盖 Builder 设置(5.4)

## Quick Start

**Gradle:**
```groovy
dependencies {
    implementation(platform("com.squareup.okhttp3:okhttp-bom:5.4.0"))
    implementation("com.squareup.okhttp3:okhttp")
    implementation("com.squareup.okhttp3:logging-interceptor")
}
```

**Maven (JVM — must use `okhttp-jvm`):**
```xml
<!-- 版本用 okhttp-bom 统一管理（见 references/configuration.md） -->
<dependency>
    <groupId>com.squareup.okhttp3</groupId>
    <artifactId>okhttp-jvm</artifactId>
    <version>5.4.0</version>
</dependency>
```

**Minimal GET:**
```java
OkHttpClient client = new OkHttpClient();
Request request = new Request.Builder().url("https://api.example.com/users").build();
try (Response response = client.newCall(request).execute()) {
    System.out.println(response.body().string());
}
```

## Workflow

Step 1. **Confirm environment** — Java 8+ 或 Android 5+；Maven 用 `okhttp-jvm`，Gradle 用 `okhttp`
Step 2. **Configure OkHttpClient** — 超时、连接池、缓存、拦截器、TLS
Step 3. **Build Request** — URL、方法、请求头、请求体
Step 4. **Execute Call** — 同步 `execute()` 或异步 `enqueue()`
Step 5. **Handle Response** — 校验状态码、读 body、错误处理

## Critical: OkHttpClient Configuration

```java
OkHttpClient client = new OkHttpClient.Builder()
    .connectTimeout(10, TimeUnit.SECONDS)
    .readTimeout(30, TimeUnit.SECONDS)
    .callTimeout(60, TimeUnit.SECONDS)    // 整个调用的总超时
    .connectionPool(new ConnectionPool(5, 5, TimeUnit.MINUTES))
    .cache(new Cache(new File("cache-dir"), 50L * 1024L * 1024L)) // 50 MiB
    .addInterceptor(new LoggingInterceptor())      // 应用层拦截器
    .addNetworkInterceptor(new NetworkInterceptor()) // 网络层拦截器
    .build();
```

| Builder Method | Impact | Default |
|---------------|--------|---------|
| `connectTimeout` / `readTimeout` / `writeTimeout` | 各阶段超时 | 10 秒 |
| `callTimeout` | 整个调用总超时 | 无限制 |
| `connectionPool(ConnectionPool)` | 连接池 | 5 空闲 / 5 分钟保活 |
| `cache(Cache)` | 响应缓存 | 关闭（null） |
| `retryOnConnectionFailure` | 陈旧连接重试 | true |
| `certificatePinner(CertificatePinner)` | 证书锁定 | 无 |
| `eventListenerFactory` | 事件监控 | 无 |

完整 Builder 参考（dns/proxy/authenticator/connectionSpecs 等）见 [references/configuration.md](references/configuration.md)。

## Critical: Making Requests

```java
RequestBody body = RequestBody.create("{\"name\":\"Alice\"}", MediaType.get("application/json"));
Request request = new Request.Builder().url("https://api.example.com/users")
    .header("Authorization", "Bearer token123")
    .post(body)
    .build();
```

需要 form/multipart 上传、PUT/DELETE、请求改写与生命周期时深入 [references/calls.md](references/calls.md)；可运行示例见 [examples/basic-usage.md](examples/basic-usage.md)。

## Critical: Handling Responses

```java
try (Response response = client.newCall(request).execute()) {
    if (!response.isSuccessful()) throw new IOException("Unexpected code " + response);
    String body = response.body().string();
}
```

异步 `enqueue()`、follow-up、重试与 Dispatcher 并发限制时深入 [references/calls.md](references/calls.md)。

## Critical: Interceptors

```java
HttpLoggingInterceptor logging = new HttpLoggingInterceptor();
logging.setLevel(HttpLoggingInterceptor.Level.BODY);
OkHttpClient client = new OkHttpClient.Builder().addInterceptor(logging).build(); // 网络层用 addNetworkInterceptor
```

应用层 vs 网络层拦截器区别、GzipRequestInterceptor、请求/响应改写深入 [references/interceptors.md](references/interceptors.md)；更多示例见 [examples/interceptors-examples.md](examples/interceptors-examples.md)。

## Critical: Caching

```java
OkHttpClient client = new OkHttpClient.Builder()
    .cache(new Cache(new File("cache-dir"), 50L * 1024L * 1024L)) // 50 MiB，缓存默认关闭
    .build();
```

淘汰策略（`cache.evictAll()` / `cache.urls()`）、CacheHit/Miss 事件、故障排查深入 [references/caching.md](references/caching.md)；配置示例见 [examples/caching-examples.md](examples/caching-examples.md)。

## Critical: Connections

OkHttp uses a layered model: **URL → Address → Route → Connection**。Fast Fallback（Happy Eyeballs, 5.0+ 默认开启）并发尝试 IPv6/IPv4，先成功者胜出，250ms 后取消其余。

连接池行为、Route 选择、Fast Fallback 细节深入 [references/connections.md](references/connections.md)。

## Critical: HTTPS/TLS

内置 ConnectionSpec：`RESTRICTED_TLS`（合规最严）、`MODERN_TLS`（默认）、`COMPATIBLE_TLS`（老服务器回退）、`CLEARTEXT`（仅 http://）。

**Certificate pinning:**
```java
OkHttpClient client = new OkHttpClient.Builder()
    .certificatePinner(new CertificatePinner.Builder()
        .add("publicobject.com", "sha256/afwiKY3RxoMmLkuRW1l7QsPZTJPwDS2pdDROQjXw8ig=")
        .build())
    .build();
```

TLS 调试、自定义 TrustManager、cipher suites 深入 [references/https.md](references/https.md)；回退配置示例见 [examples/https-examples.md](examples/https-examples.md)。

## Critical: Recipes (Common Patterns)

| Pattern | Description |
|---------|-------------|
| Synchronous GET | `client.newCall(request).execute()` |
| Asynchronous GET | `client.newCall(request).enqueue(callback)` |
| POST String/File | `RequestBody.create(content, mediaType)` |
| POST Form | `FormBody.Builder().add(name, value)` |
| Multipart Upload | `MultipartBody.Builder().addFormDataPart(...)` |
| Per-call Config | `client.newBuilder().readTimeout(...).build()` |
| Authentication | `OkHttpClient.Builder().authenticator(...)` |
| Cancellation | `call.cancel()` |
| Upload Progress | Wrap RequestBody with ForwardingSink |

完整代码见 [references/recipes.md](references/recipes.md)。

## Critical: Security

TLS 用默认 `MODERN_TLS`、老服务器回退 `COMPATIBLE_TLS`；`CertificatePinner` 限制可信 CA；自定义 TrustManager 需服务端 TLS 管理员审批；跨平台一致性可用 Conscrypt (BoringSSL)。TLS 历史与 provider 配置深入 [references/security.md](references/security.md)。

## Critical: Events (EventListener)

成功调用事件序列：`callStart → dnsStart → dnsEnd → connectStart → secureConnectStart → secureConnectEnd → connectEnd → connectionAcquired → requestHeadersStart → requestHeadersEnd → responseHeadersStart → responseHeadersEnd → responseBodyStart → responseBodyEnd → connectionReleased → callEnd`（复用连接跳过 connect 段）。

```java
EventListener.Factory factory = call -> new TimingEventListener(); // 并发调用必须用 Factory
```

完整 EventListener 实现、失败/重试事件、10% 采样深入 [references/events.md](references/events.md)。

## Critical: MockWebServer

```java
MockWebServer server = new MockWebServer();
server.enqueue(new MockResponse().setBody("Hello World!"));
server.start();
Request request = new Request.Builder().url(server.url("/")).build();
try (Response response = client.newCall(request).execute()) {
    assertEquals("Hello World!", response.body().string());
}
server.shutdown();
```

Maven 用 `mockwebserver3` 坐标（test scope）；RecordedRequest 断言与 HTTPS/HTTP2 测试深入 [references/calls.md](references/calls.md)。

## Quick Fixes

| Error | Cause | Fix |
|-------|-------|-----|
| `java.lang.NoClassDefFoundError: kotlin/jvm/internal/...` | Missing Kotlin stdlib | OkHttp 5.x is KMP; ensure `okhttp-jvm` in Maven or `okhttp` in Gradle |
| `SSLHandshakeException` | TLS version mismatch | Check ConnectionSpec; try `COMPATIBLE_TLS` fallback |
| `SocketTimeoutException` | Server too slow | Increase `readTimeout` or `callTimeout` |
| `ConnectionPool` exhaustion | Too many concurrent requests | Increase pool size or use async calls with Dispatcher limits |
| `IllegalStateException: cache is closed` | Cache directory conflict | Ensure single Cache instance per directory |
| `Certificate pinning failure` | Pin mismatch | Update pins after certificate rotation |
| `IOException: Canceled` | Call canceled | Check cancellation logic; don't cancel prematurely |
| `ProtocolException: HTTP/209` | Invalid HTTP method | OkHttp follows RFC; use POST instead of GET with body |
| Maven `okhttp` artifact empty | KMP artifact issue | Use `okhttp-jvm` for Maven projects |
| GraalVM native image fails | Missing reflection config | See okcurl module for example GraalVM config |

## Gotchas

1. **Maven must use `okhttp-jvm`** — OkHttp 5.x is Kotlin Multiplatform; the `okhttp` artifact is empty in Maven. Use `okhttp-jvm` for JVM projects.
2. **GET cannot have a body** — OkHttp follows HTTP RFC strictly. Use POST for requests with body.
3. **Cache is off by default** — Must explicitly configure `Cache` in OkHttpClient.Builder.
4. **Cache directory exclusive** — One Cache instance per directory. Don't share directories.
5. **Read response fully** — Cached responses require full read; partial reads won't cache.
6. **Close Response bodies** — Always close Response (use try-with-resources) to avoid connection leaks.
7. **Application vs Network interceptors** — Application interceptors run once (even for cache); Network interceptors run for each network call.
8. **Fast Fallback is default in 5.x** — Concurrent IPv4/IPv6 attempts. Disable with `fastFallback(false)` if needed.
9. **ConnectionSpec changes per release** — TLS versions and cipher suites may change. Stay up-to-date.
10. **Certificate pinning coordination** — Requires server TLS admin approval. Pins must be updated when certificates rotate.
11. **Dispatcher limits** — Default: 5 concurrent per host, 64 total. Configure via `dispatcher(new Dispatcher(executorService))`.
12. **Transparent GZIP** — OkHttp adds `Accept-Encoding: gzip` automatically. Interceptors see compressed data at network level.

## References

**references/ — 深入参考（按需读）：**

| 文件 | 何时读 |
|------|--------|
| [calls.md](references/calls.md) | 请求/响应生命周期、改写、follow-up、重试、Dispatcher |
| [configuration.md](references/configuration.md) | OkHttpClient.Builder 全量配置、Maven/Gradle/BOM 依赖 |
| [connections.md](references/connections.md) | URL/Address/Route/Connection 模型、连接池、Fast Fallback |
| [caching.md](references/caching.md) | 缓存配置、缓存事件、目录管理、淘汰 |
| [events.md](references/events.md) | EventListener 完整实现、失败/重试事件、采样 |
| [https.md](references/https.md) | ConnectionSpec、TLS 调试、证书锁定、自定义 TrustManager |
| [interceptors.md](references/interceptors.md) | 应用层 vs 网络层、请求/响应改写 |
| [recipes.md](references/recipes.md) | GET/POST/Form/Multipart/认证/上传进度常见模式 |
| [security.md](references/security.md) | TLS 配置演进、证书 provider、Conscrypt |

**examples/ — 可运行示例（动手时读）：**

| 文件 | 何时读 |
|------|--------|
| [basic-usage.md](examples/basic-usage.md) | 同步/异步 GET、POST JSON 等最小可运行用法 |
| [caching-examples.md](examples/caching-examples.md) | 缓存开启、淘汰、条件请求完整示例 |
| [https-examples.md](examples/https-examples.md) | ConnectionSpec 回退、证书锁定、自定义 TLS 示例 |
| [interceptors-examples.md](examples/interceptors-examples.md) | 日志/认证/重试拦截器完整示例 |
