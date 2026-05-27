import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options:
        DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

String buildApiUrl(String url) {
  if (kIsWeb) {
    return 'https://corsproxy.io/?${Uri.encodeComponent(url)}';
  }

  return url;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Compendium',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream:
          FirebaseAuth.instance
              .authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child:
                  CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData) {
          return const HelloScreen();
        }

        return const MainMenu();
      },
    );
  }
}

class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  Future<void> _signInWithGoogle(
    BuildContext context,
  ) async {
    try {
      if (kIsWeb) {
        final provider =
            GoogleAuthProvider();

        await FirebaseAuth.instance
            .signInWithPopup(provider);
      } else {
        final googleSignIn =
            GoogleSignIn();

        final googleUser =
            await googleSignIn.signIn();

        if (googleUser == null) return;

        final googleAuth =
            await googleUser
                .authentication;

        final credential =
            GoogleAuthProvider
                .credential(
                  accessToken:
                      googleAuth.accessToken,
                  idToken:
                      googleAuth.idToken,
                );

        await FirebaseAuth.instance
            .signInWithCredential(
              credential,
            );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
              SnackBar(
                content: Text(
                  'Erro Google Sign-In: $e',
                ),
              ),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(
            maxWidth: 400,
          ),
          child: Padding(
            padding:
                const EdgeInsets.all(
              24,
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment
                      .stretch,
              children: [
                Center(
                  child: Image.asset(
                    'assets/compendium.png',
                    height: 100,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(
                  height: 32,
                ),

                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) =>
                                const LoginScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'Entrar',
                  ),
                ),

                const SizedBox(
                  height: 16,
                ),

                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) =>
                                const RegisterScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'Registrar',
                  ),
                ),

                const SizedBox(
                  height: 16,
                ),

                OutlinedButton.icon(
                  onPressed:
                      () =>
                          _signInWithGoogle(
                            context,
                          ),
                  icon: const Icon(
                    Icons.login,
                  ),
                  label: const Text(
                    'Entrar com Google',
                  ),
                ),

                const SizedBox(
                  height: 16,
                ),

                Align(
                  alignment:
                      Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) =>
                                  const AboutScreen(),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      foregroundColor:
                          Colors.grey,
                    ),
                    child: const Text(
                      'Sobre',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {
  final _emailController =
      TextEditingController();

  final _passwordController =
      TextEditingController();

  String? _errorMessage;

  bool _loading = false;

  Future<void> _login() async {
    final email =
        _emailController.text.trim();

    final password =
        _passwordController.text.trim();

    if (email.isEmpty ||
        password.isEmpty) {
      setState(() {
        _errorMessage =
            'Preencha todos os campos.';
      });

      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: email,
            password: password,
          );

      if (mounted) {
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = e.message;
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text('Entrar')),
      body: Padding(
        padding:
            const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller:
                  _emailController,
              decoration:
                  const InputDecoration(
                labelText: 'E-mail',
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller:
                  _passwordController,
              obscureText: true,
              decoration:
                  const InputDecoration(
                labelText: 'Senha',
              ),
            ),

            const SizedBox(height: 20),

            if (_errorMessage != null)
              Text(
                _errorMessage!,
                style: const TextStyle(
                  color: Colors.red,
                ),
              ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed:
                  _loading ? null : _login,
              child:
                  _loading
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                      : const Text(
                        'Entrar',
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class RegisterScreen
    extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState
    extends State<RegisterScreen> {
  final _usernameController =
      TextEditingController();

  final _emailController =
      TextEditingController();

  final _phoneController =
      TextEditingController();

  final _passwordController =
      TextEditingController();

  final _confirmController =
      TextEditingController();

  String? _errorMessage;

  bool _loading = false;

  Future<void> _register() async {
    final username =
        _usernameController.text.trim();

    final email =
        _emailController.text.trim();

    final phone =
        _phoneController.text.trim();

    final password =
        _passwordController.text;

    final confirm =
        _confirmController.text;

    if (username.isEmpty ||
        email.isEmpty ||
        phone.isEmpty ||
        password.isEmpty ||
        confirm.isEmpty) {
      setState(() {
        _errorMessage =
            'Todos os campos devem ser preenchidos.';
      });

      return;
    }

    if (password != confirm) {
      setState(() {
        _errorMessage =
            'As senhas não combinam.';
      });

      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: email,
            password: password,
          );

      await FirebaseAuth.instance
          .currentUser
          ?.updateDisplayName(username);

      if (mounted) {
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = e.message;
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text('Registrar')),
      body: Padding(
        padding:
            const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller:
                    _usernameController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Nome de Usuário',
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller:
                    _emailController,
                decoration:
                    const InputDecoration(
                  labelText: 'E-mail',
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller:
                    _phoneController,
                decoration:
                    const InputDecoration(
                  labelText: 'Telefone',
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller:
                    _passwordController,
                obscureText: true,
                decoration:
                    const InputDecoration(
                  labelText: 'Senha',
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller:
                    _confirmController,
                obscureText: true,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Confirmar Senha',
                ),
              ),

              const SizedBox(height: 20),

              if (_errorMessage != null)
                Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed:
                    _loading
                        ? null
                        : _register,
                child:
                    _loading
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                        : const Text(
                          'Registrar',
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HelloScreen extends StatefulWidget {
  const HelloScreen({super.key});

  @override
  State<HelloScreen> createState() =>
      _HelloScreenState();
}

class _HelloScreenState
    extends State<HelloScreen> {
  int _selectedIndex = 0;

  final _pages = const [
    HomeTab(),
    FavoritesTab(),
  ];

  Future<void> _logout() async {
    await FirebaseAuth.instance
        .signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user =
        FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Olá, ${user?.displayName ?? 'Usuário'}',
        ),
        actions: [
          IconButton(
            onPressed: _logout,
            icon:
                const Icon(Icons.logout),
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar:
          BottomNavigationBar(
            currentIndex:
                _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex =
                    index;
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon:
                    Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon:
                    Icon(Icons.favorite),
                label: 'Favoritos',
              ),
            ],
          ),
    );
  }
}

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() =>
      _HomeTabState();
}

class _HomeTabState
    extends State<HomeTab> {
  List<Map<String, dynamic>>
  laws = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLaws();
  }

  Future<void> _loadLaws() async {
    final firestore =
        FirebaseFirestore.instance;

    try {
      final response = await http
          .get(
            Uri.parse(
              buildApiUrl(
                'https://dadosabertos.camara.leg.br/api/v2/proposicoes?siglaTipo=PL&ordem=DESC&ordenarPor=id&itens=20',
              ),
            ),
            headers: {
              'Accept':
                  'application/json',
            },
          )
          .timeout(
            const Duration(
              seconds: 10,
            ),
          );

      if (response.statusCode != 200) {
        throw Exception(
          'Erro HTTP ${response.statusCode}',
        );
      }

      final decoded =
          jsonDecode(response.body);

      final List data =
          decoded['dados'];

      final loaded =
          data.map((item) {
            return {
              'id':
                  item['id']
                      .toString(),
              'title':
                  'PL ${item['numero']}/${item['ano']}',
              'description':
                  item['ementa'] ??
                      '',
            };
          }).toList();

      final batch =
          firestore.batch();

      for (final item in loaded) {
        final docRef = firestore
            .collection(
              'cached_laws',
            )
            .doc(item['id']);

        batch.set(docRef, {
          'id': item['id'],
          'title': item['title'],
          'description':
              item['description'],
          'updatedAt':
              FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      if (mounted) {
        setState(() {
          laws =
              List<Map<String, dynamic>>.from(
                loaded,
              );

          _loading = false;
        });
      }
    } catch (e) {
      try {
        final snapshot =
            await firestore
                .collection(
                  'cached_laws',
                )
                .get(
                  const GetOptions(
                    source:
                        Source.serverAndCache,
                  ),
                );

        if (snapshot.docs.isEmpty) {
          throw Exception(
            'Cache vazio.',
          );
        }

        final cached =
            snapshot.docs.map((doc) {
              final data = doc.data();

              return {
                'id':
                    data['id']
                        ?.toString() ??
                    '',
                'title':
                    data['title']
                        ?.toString() ??
                    '',
                'description':
                    data['description']
                        ?.toString() ??
                    '',
              };
            }).toList();

        cached.sort((a, b) {
          return b['id']
              .toString()
              .compareTo(
                a['id'].toString(),
              );
        });

        if (mounted) {
          setState(() {
            laws =
                List<Map<String, dynamic>>.from(
                  cached.take(20),
                );

            _loading = false;
          });

          ScaffoldMessenger.of(context)
              .showSnackBar(
                const SnackBar(
                  content: Text(
                    'API indisponível. Exibindo cache do Firestore.',
                  ),
                ),
              );
        }
      } catch (cacheError) {
        if (mounted) {
          setState(() {
            _loading = false;
          });

          ScaffoldMessenger.of(context)
              .showSnackBar(
                SnackBar(
                  content: Text(
                    'Erro API: $e | Cache: $cacheError',
                  ),
                ),
              );
        }
      }
    }
  }

  Future<void> _favoriteLaw(
    Map<String, dynamic> item,
  ) async {
    try {
      final user =
          FirebaseAuth.instance
              .currentUser;

      if (user == null) return;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .doc(item['id'])
          .set({
        'id': item['id'],
        'title': item['title'],
        'description':
            item['description'],
        'createdAt':
            FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
              const SnackBar(
                content: Text(
                  'Favoritado com sucesso.',
                ),
              ),
            );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
              SnackBar(
                content:
                    Text('Erro: $e'),
              ),
            );
      }
    }
  }

  Widget _buildCard(
    Map<String, dynamic> item,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) =>
                    LawDetailScreen(
                      lawId: item['id'],
                      title:
                          item['title'],
                    ),
          ),
        );
      },
      child: Container(
        margin:
            const EdgeInsets.only(
          bottom: 16,
        ),
        padding:
            const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:
              const Color(0xFFEFEFEF),
          borderRadius:
              BorderRadius.circular(
            16,
          ),
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment
                  .start,
          children: [
            Text(
              item['title'],
              style:
                  const TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              item['description'],
              maxLines: 4,
              overflow:
                  TextOverflow.ellipsis,
            ),

            const SizedBox(height: 12),

            Align(
              alignment:
                  Alignment.centerRight,
              child: IconButton(
                icon: const Icon(
                  Icons.favorite_border,
                ),
                onPressed:
                    () =>
                        _favoriteLaw(
                          item,
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child:
            CircularProgressIndicator(),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLaws,
      child: ListView(
        padding:
            const EdgeInsets.all(16),
        children: [
          const Text(
            'Projetos de Lei',
            style: TextStyle(
              fontSize: 24,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          ...laws.map(_buildCard),
        ],
      ),
    );
  }
}

class LawDetailScreen
    extends StatefulWidget {
  final String lawId;
  final String title;

  const LawDetailScreen({
    super.key,
    required this.lawId,
    required this.title,
  });

  @override
  State<LawDetailScreen>
      createState() =>
          _LawDetailScreenState();
}

class _LawDetailScreenState
    extends State<LawDetailScreen> {
  bool _loading = true;

  String _text = '';

  @override
  void initState() {
    super.initState();
    _loadLawText();
  }

  Future<void> _loadLawText() async {
    try {
      final response = await http.get(
        Uri.parse(
          buildApiUrl(
            'https://dadosabertos.camara.leg.br/api/v2/proposicoes/${widget.lawId}',
          ),
        ),
        headers: {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Erro HTTP ${response.statusCode}',
        );
      }

      final decoded =
          jsonDecode(response.body);

      final dados =
          decoded['dados'];

      final text =
          dados['ementaDetalhada'] ??
              dados['ementa'] ??
              dados['descricaoTipo'] ??
              'Texto indisponível.';

      await FirebaseFirestore.instance
          .collection(
            'cached_law_details',
          )
          .doc(widget.lawId)
          .set({
        'lawId': widget.lawId,
        'title': widget.title,
        'text': text,
        'updatedAt':
            FieldValue.serverTimestamp(),
      });

      if (mounted) {
        setState(() {
          _text = text;
          _loading = false;
        });
      }
    } catch (e) {
      try {
        final cachedDoc =
            await FirebaseFirestore
                .instance
                .collection(
                  'cached_law_details',
                )
                .doc(widget.lawId)
                .get();

        if (!cachedDoc.exists) {
          throw Exception(
            'Nenhum cache encontrado.',
          );
        }

        final data =
            cachedDoc.data()!;

        if (mounted) {
          setState(() {
            _text =
                data['text'] ??
                'Texto indisponível.';

            _loading = false;
          });

          ScaffoldMessenger.of(context)
              .showSnackBar(
                const SnackBar(
                  content: Text(
                    'API indisponível. Exibindo cache.',
                  ),
                ),
              );
        }
      } catch (cacheError) {
        if (mounted) {
          setState(() {
            _text =
                'Erro: $e | Cache: $cacheError';

            _loading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: Text(widget.title)),
      body:
          _loading
              ? const Center(
                child:
                    CircularProgressIndicator(),
              )
              : Padding(
                padding:
                    const EdgeInsets.all(
                  24,
                ),
                child:
                    SingleChildScrollView(
                  child: SelectableText(
                    _text,
                    style:
                        const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
    );
  }
}

class FavoritesTab extends StatefulWidget {
  const FavoritesTab({super.key});

  @override
  State<FavoritesTab> createState() =>
      _FavoritesTabState();
}

class _FavoritesTabState
    extends State<FavoritesTab> {
  final TextEditingController
      _searchController =
      TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user =
        FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(
        child: Text(
          'Usuário não autenticado.',
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding:
              const EdgeInsets.fromLTRB(
            16,
            16,
            16,
            8,
          ),
          child: TextField(
            controller:
                _searchController,
            decoration:
                InputDecoration(
              hintText:
                  'Pesquisar favoritos...',
              prefixIcon:
                  const Icon(
                Icons.search,
              ),
              suffixIcon:
                  _searchQuery.isNotEmpty
                      ? IconButton(
                        icon:
                            const Icon(
                          Icons.clear,
                        ),
                        onPressed: () {
                          _searchController
                              .clear();

                          setState(() {
                            _searchQuery =
                                '';
                          });
                        },
                      )
                      : null,
              border:
                  OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
              ),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery =
                    value.trim()
                        .toLowerCase();
              });
            },
          ),
        ),

        Expanded(
          child:
              StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore
                .instance
                .collection('users')
                .doc(user.uid)
                .collection(
                  'favorites',
                )
                .orderBy(
                  'createdAt',
                  descending: true,
                )
                .snapshots(),
            builder: (
              context,
              snapshot,
            ) {
              if (snapshot
                      .connectionState ==
                  ConnectionState
                      .waiting) {
                return const Center(
                  child:
                      CircularProgressIndicator(),
                );
              }

              if (!snapshot.hasData ||
                  snapshot
                      .data!
                      .docs
                      .isEmpty) {
                return const Center(
                  child: Text(
                    'Nenhum favorito ainda.',
                  ),
                );
              }

              final docs =
                  snapshot.data!.docs;

              final filteredDocs =
                  docs.where((doc) {
                final data =
                    doc.data()
                        as Map<
                          String,
                          dynamic
                        >;

                final title =
                    (data['title'] ??
                            '')
                        .toString()
                        .toLowerCase();

                return title.contains(
                  _searchQuery,
                );
              }).toList();

              if (filteredDocs
                  .isEmpty) {
                return const Center(
                  child: Text(
                    'Nenhum resultado encontrado.',
                  ),
                );
              }

              return ListView.builder(
                padding:
                    const EdgeInsets.all(
                  16,
                ),
                itemCount:
                    filteredDocs.length,
                itemBuilder: (
                  context,
                  index,
                ) {
                  final data =
                      filteredDocs[index]
                              .data()
                          as Map<
                            String,
                            dynamic
                          >;

                  return FavoriteCard(
                    docId:
                        filteredDocs[index]
                            .id,
                    data: data,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class FavoriteCard
    extends StatelessWidget {
  final String docId;

  final Map<String, dynamic> data;

  const FavoriteCard({
    super.key,
    required this.docId,
    required this.data,
  });

  Future<void> _deleteFavorite()
      async {
    final user =
        FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(docId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 16,
      ),
      padding:
          const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            const Color(0xFFEFEFEF),
        borderRadius:
            BorderRadius.circular(
          16,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            data['title'] ?? '',
            style:
                const TextStyle(
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            data['description'] ?? '',
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.visibility,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) =>
                              LawDetailScreen(
                                lawId:
                                    data['id'],
                                title:
                                    data['title'],
                              ),
                    ),
                  );
                },
              ),

              IconButton(
                icon: const Icon(
                  Icons.note,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) =>
                              NoteScreen(
                                docId: docId,
                                data: data,
                              ),
                    ),
                  );
                },
              ),

              IconButton(
                icon: const Icon(
                  Icons.delete,
                ),
                onPressed:
                    _deleteFavorite,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class NoteScreen
    extends StatefulWidget {
  final String docId;

  final Map<String, dynamic> data;

  const NoteScreen({
    super.key,
    required this.docId,
    required this.data,
  });

  @override
  State<NoteScreen> createState() =>
      _NoteScreenState();
}

class _NoteScreenState
    extends State<NoteScreen> {
  late TextEditingController
      _controller;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text:
          widget.data['note'] ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  Future<void> _saveNote() async {
    final user =
        FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() {
      _saving = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .doc(widget.docId)
          .update({
        'note':
            _controller.text.trim(),
        'updatedAt':
            FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
              const SnackBar(
                content: Text(
                  'Nota salva com sucesso.',
                ),
              ),
            );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
              SnackBar(
                content:
                    Text('Erro: $e'),
              ),
            );
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Notas'),
        actions: [
          IconButton(
            icon:
                _saving
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                    : const Icon(
                      Icons.save,
                    ),
            onPressed:
                _saving
                    ? null
                    : _saveNote,
          ),
        ],
      ),
      body: Padding(
        padding:
            const EdgeInsets.all(
          16,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment
                  .start,
          children: [
            Text(
              widget.data['title'] ??
                  '',
              style:
                  const TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              widget.data['description'] ??
                  '',
              style:
                  const TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: TextField(
                controller:
                    _controller,
                expands: true,
                maxLines: null,
                minLines: null,
                textAlignVertical:
                    TextAlignVertical.top,
                decoration:
                    const InputDecoration(
                  hintText:
                      'Digite suas anotações...',
                  border:
                      OutlineInputBorder(),
                ),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child:
                  ElevatedButton.icon(
                onPressed:
                    _saving
                        ? null
                        : _saveNote,
                icon: const Icon(
                  Icons.save,
                ),
                label: const Text(
                  'Salvar Nota',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutScreen
    extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text('Sobre')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Aplicativo de legislação integrado à API pública da Câmara dos Deputados.',
          style: TextStyle(
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}