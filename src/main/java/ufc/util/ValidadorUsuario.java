package ufc.util;

import java.nio.charset.StandardCharsets;
import java.util.regex.Pattern;

/**
 * Validação dos dados de usuário.
 */
public final class ValidadorUsuario {

    private static final Pattern FORMATO_LOGIN = Pattern.compile("[A-Za-z0-9._-]{6,50}");
    private static final Pattern FORMATO_EMAIL = Pattern.compile("[^@\\s]+@[^@\\s]+\\.[^@\\s]+");
    public static final int TAMANHO_MINIMO_SENHA = 6;
    public static final int TAMANHO_MAXIMO_SENHA_BYTES = 72; // pelo visto o bcrypt só lê os primeiros 72 bytes

    private ValidadorUsuario() {
    }

    public static String validarDados(String nome, String login, String email, String endereco) {
        if (vazio(nome) || vazio(login) || vazio(email) || vazio(endereco)) {
            return "Preencha todos os campos.";
        }
        if (nome.length() > 150 || endereco.length() > 255) {
            return "O nome deve ter até 150 caracteres e o endereço até 255.";
        }
        String erroLogin = validarLogin(login);
        if (erroLogin != null) {
            return erroLogin;
        }
        if (email.length() > 150 || !FORMATO_EMAIL.matcher(email).matches()) {
            return "Informe um e-mail válido.";
        }
        return null;
    }

    public static String validarLogin(String login) {
        if (vazio(login) || !FORMATO_LOGIN.matcher(login).matches()) {
            return "O nome de usuário deve ter de 6 a 50 caracteres, usando apenas letras, números, "
                 + "ponto, hífen ou sublinhado.";
        }
        return null;
    }

    public static String validarNovaSenha(String senha, String confirmacao) {
        if (senha == null || senha.isEmpty()) {
            return "Preencha todos os campos.";
        }
        if (senha.length() < TAMANHO_MINIMO_SENHA) {
            return "A senha deve ter pelo menos " + TAMANHO_MINIMO_SENHA + " caracteres.";
        }
        if (senha.getBytes(StandardCharsets.UTF_8).length > TAMANHO_MAXIMO_SENHA_BYTES) {
            return "A senha é longa demais. Tente novamente.";
        }
        if (!senha.equals(confirmacao)) {
            return "As senhas digitadas não são iguais.";
        }
        return null;
    }

    // limpa espaços vazios em strings
    public static String limpar(String valor) {
        return valor == null ? null : valor.trim();
    }

    // padroniza os emails
    public static String normalizarEmail(String email) {
        return email == null ? null : email.trim().toLowerCase();
    }

    public static boolean vazio(String valor) {
        return valor == null || valor.isEmpty();
    }
}
