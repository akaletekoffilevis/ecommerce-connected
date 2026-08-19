# E-commerce Connected - Flutter + DummyJSON

Application e-commerce Flutter connectée à une API réelle (DummyJSON) avec architecture Clean, authentification JWT, cache local Hive et mode hors-ligne.

## Architecture

```
lib/
├── core/
│   ├── config/           # Configuration (baseUrl, endpoints)
│   ├── errors/           # Exceptions & Failures (ServerException, NetworkException, CacheException)
│   ├── network/          # Dio client, interceptors (Auth, Error), TokenStorage, NetworkInfo
│   ├── providers/        # Providers infrastructure partagés
│   └── router/           # go_router avec redirect auth
├── features/
│   ├── auth/             # Authentification JWT
│   │   ├── data/
│   │   │   ├── datasources/    # Remote (API) + Local (Hive)
│   │   │   ├── models/         # UserModel, AuthResponseModel (fromJson/toJson)
│   │   │   └── repositories/   # AuthRepositoryImpl
│   │   ├── domain/
│   │   │   ├── entities/       # User, AuthTokens
│   │   │   ├── repositories/   # AuthRepository (interface)
│   │   │   └── usecases/       # Login, Register, Logout
│   │   └── presentation/
│   │       ├── providers/      # AuthNotifier, tokenStorage, apiClient
│   │       └── screens/        # LoginScreen, RegisterScreen
│   ├── products/         # Catalogue produits
│   │   ├── data/
│   │   │   ├── datasources/    # ProductRemoteDataSource, ProductLocalDataSource (cache Hive)
│   │   │   ├── models/         # ProductModel
│   │   │   └── repositories/   # ProductRepositoryImpl
│   │   ├── domain/
│   │   │   ├── entities/       # Product
│   │   │   ├── repositories/   # ProductRepository
│   │   │   └── usecases/       # GetProducts, SearchProducts
│   │   └── presentation/
│   │       ├── providers/      # ProductsNotifier, search, categories
│   │       ├── screens/        # ProductsScreen, ProductDetailScreen
│   │       └── widgets/        # ProductCard, SearchBar
│   ├── cart/             # Panier d'achat (persisté Hive)
│   └── profile/          # Profil utilisateur
```

## Fonctionnalités

| Fonctionnalité | Implémentation |
|---|---|
| **Auth JWT** | Login/Register/Logout + Refresh token automatique via interceptor |
| **Produits (3+ écrans)** | Liste, Détail, Recherche, Catégories |
| **Cache local** | Hive (produits, catégories, panier) |
| **Mode hors-ligne** | Fallback sur cache si pas de réseau (NetworkInfo + Connectivity) |
| **Gestion erreurs** | ErrorInterceptor → ServerException/NetworkException → UI messages |
| **Repository Pattern** | Interface domain + implémentation data |
| **Tests** | 3 tests repository (auth, products, cart) avec mocktail |

## API

**DummyJSON** (https://dummyjson.com) - Gratuite, sans clé API
- `POST /auth/login` - Connexion (emilys / emilyspass)
- `POST /users/add` - Inscription
- `POST /auth/refresh` - Refresh token
- `GET /products` - Liste produits (pagination)
- `GET /products/:id` - Détail produit
- `GET /products/search?q=` - Recherche
- `GET /products/category-list` - Catégories
- `GET /products/category/:category` - Produits par catégorie

## Stack technique

| Outil | Version | Usage |
|---|---|---|
| Flutter | 3.12+ | Framework |
| Riverpod | 2.6+ | State management (StateNotifier, FutureProvider, Provider) |
| Dio | 5.7+ | HTTP client + interceptors |
| go_router | 14.8+ | Navigation déclarative |
| Hive | 2.2+ | Cache local NoSQL |
| connectivity_plus | 6.1+ | Détection réseau |
| shared_preferences | 2.3+ | Tokens persistés |
| mocktail | 1.0+ | Tests unitaires |

## Démarrage

```bash
flutter pub get
flutter run
```

**Compte démo** : `emilys` / `emilyspass`

## Tests

```bash
flutter test
```

- `test/features/auth/repositories/auth_repository_test.dart`
- `test/features/products/repositories/product_repository_test.dart`
- `test/features/cart/repositories/cart_repository_test.dart`

## Providers clés

| Provider | Type | Description |
|---|---|---|
| `authProvider` | StateNotifierProvider | État auth (loading, user, error) |
| `tokenStorageProvider` | Provider | SharedPreferences wrapper |
| `apiClientProvider` | Provider | Dio configuré + interceptors |
| `productsProvider` | StateNotifierProvider | Liste produits + pagination |
| `categoriesProvider` | FutureProvider | Liste catégories |
| `searchQueryProvider` / `searchResultsProvider` | StateProvider / FutureProvider | Recherche temps réel |
| `cartProvider` | StateNotifierProvider | Panier persisté (Hive) |
| `profileProvider` | FutureProvider | Profil utilisateur |

## Mode hors-ligne

Le `ProductRepositoryImpl` vérifie `NetworkInfo.isConnected` :
- **En ligne** : Appel API → mise en cache Hive
- **Erreur serveur** : Fallback cache
- **Hors-ligne** : Lecture cache uniquement

## Captures d'écran

*(À ajouter)*

## Licence

MIT