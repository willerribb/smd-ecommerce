package ufc.util;

/**
 * Leitura dos números que chegam nos parâmetros das páginas.
 */
public final class Numeros {

    private Numeros() {
    }

    public static int lerInteiro(String valor) {
        return lerInteiro(valor, 0);
    }

    public static int lerInteiro(String valor, int seInvalido) {
        try {
            return valor == null ? seInvalido : Integer.parseInt(valor.trim());
        } catch (NumberFormatException e) {
            return seInvalido;
        }
    }
}
