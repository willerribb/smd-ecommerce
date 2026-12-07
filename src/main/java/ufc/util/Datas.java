package ufc.util;

import java.time.LocalDate;
import java.time.format.DateTimeParseException;

/**
 * Leitura das datas dos formulários.
 */
public final class Datas {

    private Datas() {
    }

    public static LocalDate ler(String valor) {
        if (valor == null || valor.trim().isEmpty()) {
            return null;
        }
        try {
            return LocalDate.parse(valor.trim());
        } catch (DateTimeParseException e) {
            return null;
        }
    }
}