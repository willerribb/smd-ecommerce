package ufc.util;

import java.util.regex.Pattern;

/**
 * Endereço dividido em logradouro, cidade, estado e CEP.
 */
public final class Endereco {

    private static final String DIVISOR = " - ";
    private static final Pattern CEP = Pattern.compile("\\d{5}-?\\d{3}");
    private static final Pattern UF = Pattern.compile("[A-Z]{2}");

    private final String logradouro;
    private final String cidade;
    private final String uf;
    private final String cep;

    public Endereco(String logradouro, String cidade, String uf, String cep) {
        this.logradouro = logradouro;
        this.cidade = cidade;
        this.uf = uf;
        this.cep = cep;
    }

    public String getLogradouro() {
        return logradouro;
    }

    public String getCidade() {
        return cidade;
    }

    public String getUf() {
        return uf;
    }

    public String getCep() {
        return cep;
    }

    public String getCidadeUfCep() {
        StringBuilder texto = new StringBuilder();
        for (String parte : new String[] {cidade, uf, cep}) {
            if (!vazio(parte)) {
                texto.append(texto.length() > 0 ? ", " : "").append(parte);
            }
        }
        return texto.toString();
    }

    public String juntar() {
        String texto = logradouro + DIVISOR + cidade + DIVISOR + uf;
        return vazio(cep) ? texto : texto + DIVISOR + cep;
    }

    public static Endereco separar(String texto) {
        if (vazio(texto)) {
            return new Endereco("", "", "", "");
        }
        String[] partes = texto.split(DIVISOR);
        if (partes.length == 3) {
            return new Endereco(partes[0], partes[1], partes[2], "");
        }
        if (partes.length == 4) {
            return new Endereco(partes[0], partes[1], partes[2], partes[3]);
        }
        return new Endereco(texto, "", "", "");
    }

    public static String validar(String logradouro, String cidade, String uf, String cep) {
        if (vazio(logradouro) || vazio(cidade) || vazio(uf)) {
            return "Preencha o endereço, a cidade e o estado.";
        }
        if (!UF.matcher(uf).matches()) {
            return "Escolha um estado da lista.";
        }
        if (!vazio(cep) && !CEP.matcher(cep).matches()) {
            return "O CEP deve ter 8 números, como 60440-900.";
        }
        if (logradouro.contains(DIVISOR) || cidade.contains(DIVISOR)) {
            return "Escreva o endereço e a cidade sem \" - \".";
        }
        return null;
    }

    public static String formatarCep(String cep) {
        if (vazio(cep)) {
            return "";
        }
        String numeros = cep.replaceAll("\\D", "");
        return numeros.length() == 8 ? numeros.substring(0, 5) + "-" + numeros.substring(5) : cep;
    }

    private static boolean vazio(String valor) {
        return valor == null || valor.trim().isEmpty();
    }
}
