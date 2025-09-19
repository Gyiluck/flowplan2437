# FlowPlan 编码规范

## 概述

本文档制定了FlowPlan项目的编码规范和最佳实践，旨在提高代码质量、可读性和可维护性。所有团队成员应严格遵守这些规范。

## 通用规范

### 命名约定

#### 文件和目录命名
- **Java文件**: 使用PascalCase，如 `UserService.java`
- **Dart文件**: 使用snake_case，如 `user_service.dart`
- **目录名**: 使用kebab-case，如 `user-management`
- **配置文件**: 使用kebab-case，如 `application-dev.yml`

#### 变量和方法命名
- 使用有意义的名称，避免缩写和单字母变量
- 布尔变量使用 `is`、`has`、`can` 等前缀
- 常量使用全大写加下划线

**示例**:
```java
// ✅ 好的命名
private boolean isUserActive;
private String userEmailAddress;
private static final int MAX_RETRY_COUNT = 3;

// ❌ 不好的命名
private boolean flag;
private String e;
private static final int N = 3;
```

### 注释规范

#### 类注释
```java
/**
 * 用户服务类
 * 
 * 提供用户管理相关的业务逻辑，包括用户创建、更新、删除和查询功能。
 * 
 * @author FlowPlan Team
 * @version 1.0
 * @since 2024-03-20
 */
public class UserService {
}
```

#### 方法注释
```java
/**
 * 根据用户ID获取用户信息
 * 
 * @param userId 用户ID，不能为null
 * @return 用户信息，如果用户不存在返回null
 * @throws IllegalArgumentException 当userId为null时抛出
 */
public User getUserById(Long userId) {
}
```

#### 行内注释
- 只在复杂逻辑处添加注释
- 注释应该说明"为什么"而不是"什么"
- 避免显而易见的注释

## Java后端规范

### 代码结构

#### 包结构规范
```
com.flowplan
├── auth/              # 认证模块
│   ├── controller/    # 控制器
│   ├── service/       # 业务服务
│   ├── repository/    # 数据访问
│   └── dto/          # 数据传输对象
├── project/          # 项目模块
├── todo/             # 待办模块
├── excel/            # Excel处理模块
├── ai/               # AI服务模块
├── common/           # 公共模块
│   ├── config/       # 配置
│   ├── dto/          # 公共DTO
│   ├── exception/    # 异常处理
│   └── util/         # 工具类
└── entity/           # 实体类
```

#### 分层架构规范
```java
// Controller层：处理HTTP请求
@RestController
@RequestMapping("/users")
public class UserController {
    
    @Autowired
    private UserService userService;
    
    @PostMapping
    public ResponseEntity<ApiResponse<UserResponse>> createUser(
            @Valid @RequestBody UserCreateRequest request) {
        // 仅处理请求参数验证和响应格式化
        UserResponse response = userService.createUser(request);
        return ResponseEntity.ok(ApiResponse.success("用户创建成功", response));
    }
}

// Service层：业务逻辑处理
@Service
@Transactional
public class UserService {
    
    @Autowired
    private UserRepository userRepository;
    
    public UserResponse createUser(UserCreateRequest request) {
        // 业务逻辑验证
        validateUserRequest(request);
        
        // 业务处理
        User user = convertToEntity(request);
        user = userRepository.save(user);
        
        return convertToResponse(user);
    }
}

// Repository层：数据访问
@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    
    Optional<User> findByUsername(String username);
    
    @Query("SELECT u FROM User u WHERE u.email = :email AND u.isActive = true")
    Optional<User> findActiveUserByEmail(@Param("email") String email);
}
```

### Spring Boot最佳实践

#### 配置管理
```java
// 使用@ConfigurationProperties
@ConfigurationProperties(prefix = "flowplan.security")
@Data
public class SecurityProperties {
    private String jwtSecret;
    private long jwtExpiration;
    private String tokenHeader = "Authorization";
    private String tokenPrefix = "Bearer ";
}

// 在配置类中启用
@Configuration
@EnableConfigurationProperties(SecurityProperties.class)
public class SecurityConfig {
}
```

#### 异常处理
```java
// 全局异常处理器
@RestControllerAdvice
public class GlobalExceptionHandler {
    
    @ExceptionHandler(ValidationException.class)
    public ResponseEntity<ApiResponse<Void>> handleValidation(ValidationException e) {
        return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
    }
    
    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ApiResponse<Void>> handleNotFound(ResourceNotFoundException e) {
        return ResponseEntity.status(404)
                .body(ApiResponse.error(404, e.getMessage()));
    }
}

// 自定义异常
public class ResourceNotFoundException extends RuntimeException {
    public ResourceNotFoundException(String resource, Long id) {
        super(String.format("%s with id %d not found", resource, id));
    }
}
```

#### 数据验证
```java
// DTO验证
public class UserCreateRequest {
    
    @NotBlank(message = "用户名不能为空")
    @Size(min = 3, max = 50, message = "用户名长度必须在3-50之间")
    private String username;
    
    @NotBlank(message = "邮箱不能为空")
    @Email(message = "邮箱格式不正确")
    private String email;
    
    @NotBlank(message = "密码不能为空")
    @Size(min = 8, message = "密码长度至少8位")
    @Pattern(regexp = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d).*$", 
             message = "密码必须包含大小写字母和数字")
    private String password;
}
```

### 数据库操作规范

#### JPA实体规范
```java
@Entity
@Table(name = "sys_user")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class User extends BaseEntity {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "username", unique = true, nullable = false, length = 50)
    private String username;
    
    @Column(name = "email", unique = true, nullable = false, length = 100)
    private String email;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "role", nullable = false, length = 20)
    private UserRole role;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "org_id", nullable = false)
    private Organization organization;
    
    @OneToMany(mappedBy = "creator", cascade = CascadeType.ALL, orphanRemoval = true)
    private Set<Project> createdProjects = new HashSet<>();
}

// 基础实体类
@MappedSuperclass
@Data
public abstract class BaseEntity {
    
    @CreationTimestamp
    @Column(name = "create_time", updatable = false)
    private LocalDateTime createTime;
    
    @UpdateTimestamp
    @Column(name = "update_time")
    private LocalDateTime updateTime;
}
```

#### Repository查询规范
```java
@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    
    // 简单查询使用方法名推导
    List<User> findByOrganizationIdAndIsActiveTrue(Long orgId);
    
    // 复杂查询使用@Query
    @Query("SELECT u FROM User u JOIN FETCH u.organization " +
           "WHERE u.role = :role AND u.isActive = true")
    List<User> findActiveUsersByRole(@Param("role") UserRole role);
    
    // 原生SQL查询（谨慎使用）
    @Query(value = "SELECT COUNT(*) FROM sys_user WHERE create_time >= ?1", 
           nativeQuery = true)
    Long countUsersCreatedAfter(LocalDateTime date);
    
    // 自定义更新查询
    @Modifying
    @Query("UPDATE User u SET u.isActive = false WHERE u.id = :id")
    void deactivateUser(@Param("id") Long id);
}
```

### 测试规范

#### 单元测试
```java
@ExtendWith(MockitoExtension.class)
class UserServiceTest {
    
    @Mock
    private UserRepository userRepository;
    
    @Mock
    private PasswordEncoder passwordEncoder;
    
    @InjectMocks
    private UserService userService;
    
    @Test
    @DisplayName("创建用户 - 成功场景")
    void createUser_Success() {
        // Given
        UserCreateRequest request = UserCreateRequest.builder()
                .username("testuser")
                .email("test@example.com")
                .password("password123")
                .build();
        
        User savedUser = User.builder()
                .id(1L)
                .username("testuser")
                .email("test@example.com")
                .build();
        
        when(userRepository.existsByUsername("testuser")).thenReturn(false);
        when(userRepository.existsByEmail("test@example.com")).thenReturn(false);
        when(passwordEncoder.encode("password123")).thenReturn("encodedPassword");
        when(userRepository.save(any(User.class))).thenReturn(savedUser);
        
        // When
        UserResponse response = userService.createUser(request);
        
        // Then
        assertThat(response.getId()).isEqualTo(1L);
        assertThat(response.getUsername()).isEqualTo("testuser");
        assertThat(response.getEmail()).isEqualTo("test@example.com");
        
        verify(userRepository).save(any(User.class));
    }
    
    @Test
    @DisplayName("创建用户 - 用户名已存在")
    void createUser_UsernameExists_ThrowsException() {
        // Given
        UserCreateRequest request = UserCreateRequest.builder()
                .username("existinguser")
                .build();
        
        when(userRepository.existsByUsername("existinguser")).thenReturn(true);
        
        // When & Then
        assertThatThrownBy(() -> userService.createUser(request))
                .isInstanceOf(ValidationException.class)
                .hasMessageContaining("用户名已存在");
    }
}
```

#### 集成测试
```java
@SpringBootTest
@TestPropertySource(locations = "classpath:application-test.yml")
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)
@Transactional
class UserControllerIntegrationTest {
    
    @Autowired
    private TestRestTemplate restTemplate;
    
    @Autowired
    private UserRepository userRepository;
    
    @Test
    void createUser_Integration_Success() {
        // Given
        UserCreateRequest request = UserCreateRequest.builder()
                .username("integrationtest")
                .email("integration@test.com")
                .password("password123")
                .build();
        
        // When
        ResponseEntity<ApiResponse> response = restTemplate.postForEntity(
                "/users", request, ApiResponse.class);
        
        // Then
        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(userRepository.findByUsername("integrationtest")).isPresent();
    }
}
```

## Flutter前端规范

### 项目结构规范

```
lib/
├── core/                 # 核心模块
│   ├── config/          # 配置
│   ├── router/          # 路由
│   ├── theme/           # 主题
│   └── utils/           # 工具类
├── data/                # 数据层
│   ├── datasources/     # 数据源
│   ├── models/          # 数据模型
│   └── repositories/    # 仓库实现
├── domain/              # 领域层
│   ├── entities/        # 实体
│   ├── repositories/    # 仓库接口
│   └── usecases/        # 用例
├── presentation/        # 表示层
│   ├── pages/           # 页面
│   ├── widgets/         # 组件
│   └── providers/       # 状态管理
└── main.dart           # 入口文件
```

### Dart代码规范

#### 命名规范
```dart
// 类名：PascalCase
class UserService {
}

// 变量和方法名：camelCase
String userName;
void getUserById() {}

// 常量：camelCase（私有常量以_开头）
const int maxRetryCount = 3;
const String _apiBaseUrl = 'https://api.example.com';

// 枚举：PascalCase
enum UserRole {
  admin,
  developer,
  tester,
}

// 文件名：snake_case
// user_service.dart
// project_detail_page.dart
```

#### Widget开发规范
```dart
// 有状态Widget
class ProjectDetailPage extends ConsumerStatefulWidget {
  const ProjectDetailPage({
    Key? key,
    required this.projectId,
  }) : super(key: key);
  
  final int projectId;
  
  @override
  ConsumerState<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends ConsumerState<ProjectDetailPage> {
  @override
  void initState() {
    super.initState();
    // 初始化逻辑
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(projectDetailProvider.notifier).loadProject(widget.projectId);
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final projectState = ref.watch(projectDetailProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('项目详情'),
      ),
      body: projectState.when(
        data: (project) => _buildProjectContent(project),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildErrorWidget(error),
      ),
    );
  }
  
  Widget _buildProjectContent(Project project) {
    return Column(
      children: [
        ProjectInfoCard(project: project),
        const SizedBox(height: 16),
        ProjectTodoList(projectId: project.id),
      ],
    );
  }
  
  Widget _buildErrorWidget(Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text('加载失败: $error'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ref.refresh(projectDetailProvider),
            child: Text('重试'),
          ),
        ],
      ),
    );
  }
}
```

#### Riverpod状态管理规范
```dart
// Provider定义
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    apiService: ref.read(authApiServiceProvider),
    localDataSource: ref.read(authLocalDataSourceProvider),
  );
});

// StateNotifier使用
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._authRepository) : super(const AuthState.initial());
  
  final AuthRepository _authRepository;
  
  Future<void> login(String username, String password) async {
    state = const AuthState.loading();
    
    try {
      final user = await _authRepository.login(username, password);
      state = AuthState.authenticated(user);
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }
  
  Future<void> logout() async {
    await _authRepository.logout();
    state = const AuthState.unauthenticated();
  }
}

// StateNotifierProvider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});

// State类定义
@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.authenticated(User user) = _Authenticated;
  const factory AuthState.unauthenticated() = _Unauthenticated;
  const factory AuthState.error(String message) = _Error;
}
```

#### 网络请求规范
```dart
// API服务接口
abstract class AuthApiService {
  Future<LoginResponse> login(LoginRequest request);
  Future<void> logout(String token);
  Future<LoginResponse> refreshToken(String refreshToken);
}

// API服务实现
class AuthApiServiceImpl implements AuthApiService {
  AuthApiServiceImpl(this._dio);
  
  final Dio _dio;
  
  @override
  Future<LoginResponse> login(LoginRequest request) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: request.toJson(),
      );
      
      return LoginResponse.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }
  
  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException('网络连接超时');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) {
          return AuthException('认证失败');
        } else if (statusCode == 403) {
          return AuthException('权限不足');
        }
        return ServerException('服务器错误: $statusCode');
      default:
        return NetworkException('网络连接失败');
    }
  }
}
```

### 测试规范

#### Widget测试
```dart
void main() {
  group('LoginPage', () {
    testWidgets('显示登录表单', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: LoginPage(),
          ),
        ),
      );
      
      // Assert
      expect(find.byType(TextField), findsNWidgets(2)); // 用户名和密码输入框
      expect(find.byType(ElevatedButton), findsOneWidget); // 登录按钮
      expect(find.text('登录'), findsOneWidget);
    });
    
    testWidgets('输入用户名和密码后可以登录', (WidgetTester tester) async {
      // Arrange
      final mockAuthNotifier = MockAuthNotifier();
      
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith(() => mockAuthNotifier),
          ],
          child: MaterialApp(
            home: LoginPage(),
          ),
        ),
      );
      
      // Act
      await tester.enterText(find.byKey(Key('username_field')), 'testuser');
      await tester.enterText(find.byKey(Key('password_field')), 'password');
      await tester.tap(find.byKey(Key('login_button')));
      await tester.pump();
      
      // Assert
      verify(mockAuthNotifier.login('testuser', 'password')).called(1);
    });
  });
}
```

## 代码质量保证

### 静态代码分析

#### Java (SpotBugs + Checkstyle)
```xml
<!-- build.gradle -->
plugins {
    id 'checkstyle'
    id 'com.github.spotbugs' version '5.0.13'
}

checkstyle {
    toolVersion = '10.3.4'
    configFile = file('config/checkstyle/checkstyle.xml')
}

spotbugs {
    toolVersion = '4.7.3'
    effort = 'max'
    reportLevel = 'medium'
}
```

#### Dart (analyzer)
```yaml
# analysis_options.yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  strong-mode:
    implicit-casts: false
    implicit-dynamic: false
  errors:
    missing_required_param: error
    missing_return: error
    invalid_assignment: error

linter:
  rules:
    - always_declare_return_types
    - avoid_print
    - prefer_const_constructors
    - use_key_in_widget_constructors
```

### Git提交规范

#### 提交消息格式
```
<type>(<scope>): <subject>

<body>

<footer>
```

**类型 (type)**:
- `feat`: 新功能
- `fix`: 修复bug
- `docs`: 文档更新
- `style`: 代码格式修改
- `refactor`: 代码重构
- `test`: 测试用例修改
- `chore`: 构建过程或辅助工具的变动

**示例**:
```
feat(auth): 添加JWT token刷新功能

实现了token自动刷新机制，当token即将过期时自动获取新token。

- 添加TokenRefreshInterceptor
- 更新AuthService接口
- 添加相关单元测试

Closes #123
```

### 代码审查清单

#### Java后端检查项
- [ ] 是否遵循分层架构原则
- [ ] 异常处理是否完善
- [ ] 是否有适当的日志记录
- [ ] 数据库事务是否正确
- [ ] 是否有安全漏洞
- [ ] 性能是否合理
- [ ] 单元测试覆盖率是否足够

#### Flutter前端检查项
- [ ] Widget是否可复用
- [ ] 状态管理是否合理
- [ ] 是否处理了加载和错误状态
- [ ] UI是否响应式
- [ ] 是否有内存泄漏
- [ ] 性能是否优化
- [ ] 无障碍性是否考虑

## 更新记录

| 版本 | 日期 | 修改内容 | 修改人 |
|------|------|----------|--------|
| v1.0.0 | 2024-03-20 | 初始版本，制定编码规范 | 技术团队 |

---

**最后更新：** 2024年3月20日  
**文档状态：** 已发布