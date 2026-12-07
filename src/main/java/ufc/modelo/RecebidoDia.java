package ufc.modelo;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

/**
 * Linha do relatório de valor recebido por dia.
 */
public class RecebidoDia {

    private static final DateTimeFormatter DATA = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    private final LocalDate dia;
    private final int pedidos;
    private final BigDecimal valor;

    public RecebidoDia(LocalDate dia, int pedidos, BigDecimal valor) {
        this.dia = dia;
        this.pedidos = pedidos;
        this.valor = valor;
    }

    public LocalDate getDia() {
        return dia;
    }

    public String getData() {
        return dia.format(DATA);
    }

    public int getPedidos() {
        return pedidos;
    }

    public BigDecimal getValor() {
        return valor;
    }
}
