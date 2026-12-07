package ufc.modelo;

import java.math.BigDecimal;

/**
 * Linha do relatório de compras por cliente.
 */
public class ComprasCliente {

    private final int usuarioId;
    private final String nome;
    private final String login;
    private final int compras;
    private final BigDecimal total;

    public ComprasCliente(int usuarioId, String nome, String login, int compras, BigDecimal total) {
        this.usuarioId = usuarioId;
        this.nome = nome;
        this.login = login;
        this.compras = compras;
        this.total = total;
    }

    public int getUsuarioId() {
        return usuarioId;
    }

    public String getNome() {
        return nome;
    }

    public String getLogin() {
        return login;
    }

    public int getCompras() {
        return compras;
    }

    public BigDecimal getTotal() {
        return total;
    }
}
