
class Cliente {
  final String nome;
  final String telefone;
  final String email;

  const Cliente({
    required this.nome,
    required this.telefone,
    required this.email,
  });

  Map<String, dynamic> toJson() => {
        'nome': nome,
        'telefone': telefone,
        'email': email,
      };

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      nome: json['nome'],
      telefone: json['telefone'],
      email: json['email'],
    );
  }
}
