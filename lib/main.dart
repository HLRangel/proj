import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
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
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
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

  Future<void> _signInWithGoogle(BuildContext context) async {
    try {
      if (kIsWeb) {
        GoogleAuthProvider googleProvider =
            GoogleAuthProvider();

        await FirebaseAuth.instance
            .signInWithPopup(
          googleProvider,
        );
      } else {
        final GoogleSignIn googleSignIn =
            GoogleSignIn();

        final GoogleSignInAccount? googleUser =
            await googleSignIn.signIn();

        if (googleUser == null) return;

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        final credential =
            GoogleAuthProvider.credential(
          accessToken:
              googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        await FirebaseAuth.instance
            .signInWithCredential(
          credential,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
              Text('Erro Google Sign-In: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Image.asset(
                    'assets/compendium.png',
                    height: 100,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(),
                      ),
                    );
                  },
                  child: const Text('Entrar'),
                ),

                const SizedBox(height: 16),

                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RegisterScreen(),
                      ),
                    );
                  },
                  child: const Text('Registrar'),
                ),

                const SizedBox(height: 16),

                OutlinedButton.icon(
                  onPressed: () => _signInWithGoogle(context),
                  icon: const Icon(Icons.login),
                  label: const Text('Entrar com Google'),
                ),

                const SizedBox(height: 16),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AboutScreen(),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey,
                    ),
                    child: const Text('Sobre'),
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

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController =
      TextEditingController();

  String? _errorMessage;
  bool _loading = false;

  bool _isValidEmail(String email) {
    final regex = RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    );

    return regex.hasMatch(email);
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password =
        _passwordController.text.trim();

    setState(() {
      _errorMessage = null;
    });

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage =
            'Por favor, utilize todos os campos.';
      });

      return;
    }

    if (!_isValidEmail(email)) {
      setState(() {
        _errorMessage =
            'Formato de e-mail inválido.';
      });

      return;
    }

    setState(() {
      _loading = true;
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entrar'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),

              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Senha',
                ),
              ),

              const SizedBox(height: 20),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const ForgotPasswordScreen(),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey,
                  ),
                  child: const Text(
                    'Esqueceu a senha?',
                  ),
                ),
              ),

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
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text('Entrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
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

  final _confirmPasswordController =
      TextEditingController();

  String? _errorMessage;
  bool _loading = false;

  bool _isValidEmail(String email) {
    final regex = RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    );

    return regex.hasMatch(email);
  }

  bool _isValidPhone(String phone) {
    final regex = RegExp(r'^[0-9]{8,15}$');

    return regex.hasMatch(phone);
  }

  Future<void> _register() async {
    final username =
        _usernameController.text.trim();

    final email =
        _emailController.text.trim();

    final phone =
        _phoneController.text.trim();

    final password =
        _passwordController.text;

    final confirmPassword =
        _confirmPasswordController.text;

    setState(() {
      _errorMessage = null;
    });

    if (username.isEmpty ||
        email.isEmpty ||
        phone.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      setState(() {
        _errorMessage =
            'Todos os campos devem ser preenchidos.';
      });

      return;
    }

    if (username.length < 3) {
      setState(() {
        _errorMessage =
            'O nome de usuário deve ter ao menos 3 caracteres.';
      });

      return;
    }

    if (!_isValidEmail(email)) {
      setState(() {
        _errorMessage =
            'Formato de e-mail inválido.';
      });

      return;
    }

    if (!_isValidPhone(phone)) {
      setState(() {
        _errorMessage =
            'Formato de telefone inválido.';
      });

      return;
    }

    if (password.length < 6) {
      setState(() {
        _errorMessage =
            'A senha deve ter ao menos 6 caracteres.';
      });

      return;
    }

    if (password != confirmPassword) {
      setState(() {
        _errorMessage =
            'As senhas não combinam.';
      });

      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await FirebaseAuth.instance.currentUser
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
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
                controller: _emailController,
                decoration:
                    const InputDecoration(
                  labelText: 'E-mail',
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: _phoneController,
                keyboardType:
                    TextInputType.phone,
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
                    _confirmPasswordController,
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
                    _loading ? null : _register,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text('Registrar'),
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
  List<Map<String, String>> leis = [];
  List<Map<String, String>> decretos =
      [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final leisString =
        await rootBundle.loadString(
      'assets/leis.json',
    );

    final decretosString =
        await rootBundle.loadString(
      'assets/decretos.json',
    );

    final List<dynamic> leisJson =
        jsonDecode(leisString);

    final List<dynamic> decretosJson =
        jsonDecode(decretosString);

    setState(() {
      leis = leisJson
          .map((item) =>
              Map<String, String>.from(item))
          .toList();

      decretos = decretosJson
          .map((item) =>
              Map<String, String>.from(item))
          .toList();
    });
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();

    await GoogleSignIn().signOut();
  }

  Widget _buildCard(
    BuildContext context,
    Map<String, String> item,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailScreen(
              title: item['title']!,
              text: item['text']!,
            ),
          ),
        );
      },
      child: Container(
        margin:
            const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFEFEFEF),
          borderRadius:
              BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000)
                  .withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              item['title']!,
              style: const TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              item['description']!,
              style: const TextStyle(
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) =>
                          AlertDialog(
                        title:
                            Text(item['title']!),
                        content:
                            SingleChildScrollView(
                          child: Text(
                            item['summary'] ??
                                'Sem resumo disponível.',
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(
                                    context),
                            child:
                                const Text(
                              'Fechar',
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  child:
                      const Text('Ver resumo'),
                ),

                TextButton(
                  onPressed: () async {
                    final summary =
                        item['summary'] ?? '';

                    const link =
                        'https://example.com/item';

                    final textToCopy =
                        '$summary\n\n$link';

                    await Clipboard.setData(
                      ClipboardData(
                        text: textToCopy,
                      ),
                    );

                    if (mounted) {
                      ScaffoldMessenger.of(
                              context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Copiado para a área de transferência',
                          ),
                        ),
                      );
                    }
                  },
                  child:
                      const Text('Compartilhar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Map<String, String>> items,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 16),

        ...items
            .map((item) =>
                _buildCard(context, item))
            .toList(),

        Center(
          child: TextButton(
            onPressed: () {},
            child:
                const Text('Ver mais...'),
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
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
      body: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(
            maxWidth: 600,
          ),
          child: leis.isEmpty &&
                  decretos.isEmpty
              ? const Center(
                  child:
                      CircularProgressIndicator(),
                )
              : ListView(
                  padding:
                      const EdgeInsets.all(
                          16),
                  children: [
                    _buildSection(
                      context,
                      'Novas Leis Ordinárias',
                      leis,
                    ),
                    _buildSection(
                      context,
                      'Novos Decretos',
                      decretos,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class DetailScreen extends StatelessWidget {
  final String title;
  final String text;

  const DetailScreen({
    super.key,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: Text(title)),
      body: Padding(
        padding:
            const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text('Sobre')),
      body: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(
            maxWidth: 600,
          ),
          child: Padding(
            padding:
                const EdgeInsets.all(24),
            child:
                SingleChildScrollView(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: const [
                  Text(
                    'Informação',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 16),

                  Text(
                    'Este é um aplicativo de demonstração com autenticação Firebase.',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ForgotPasswordScreen
    extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
  });

  @override
  State<ForgotPasswordScreen>
      createState() =>
          _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<
        ForgotPasswordScreen> {
  final _emailController =
      TextEditingController();

  String? _message;
  bool _loading = false;

  Future<void> _submit() async {
    final email =
        _emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        _message =
            'Por favor, insira o e-mail.';
      });

      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      await FirebaseAuth.instance
          .sendPasswordResetEmail(
        email: email,
      );

      setState(() {
        _message =
            'O link de recuperação foi enviado para $email.';
      });
    } on FirebaseAuthException catch (e) {
      setState(() {
        _message = e.message;
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Recuperar Senha'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(
              maxWidth: 400,
            ),
            child: Padding(
              padding:
                  const EdgeInsets.all(
                      24),
              child: Column(
                mainAxisSize:
                    MainAxisSize.min,
                crossAxisAlignment:
                    CrossAxisAlignment
                        .stretch,
                children: [
                  const Text(
                    'Insira seu endereço de e-mail e enviaremos o link de recuperação.',
                  ),

                  const SizedBox(
                      height: 16),

                  TextField(
                    controller:
                        _emailController,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'E-mail',
                    ),
                  ),

                  const SizedBox(
                      height: 20),

                  ElevatedButton(
                    onPressed: _loading
                        ? null
                        : _submit,
                    child: _loading
                        ? const CircularProgressIndicator()
                        : const Text(
                            'Enviar',
                          ),
                  ),

                  const SizedBox(
                      height: 16),

                  if (_message != null)
                    Text(
                      _message!,
                      style:
                          const TextStyle(
                        color:
                            Colors.grey,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}