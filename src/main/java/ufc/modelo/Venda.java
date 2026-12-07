package ufc.modelo;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

/**
 * Pedido de um cliente.
 */
public class Venda {

    private static final DateTimeFormatter DATA = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter HORA = DateTimeFormatter.ofPattern("HH:mm");

    private int id;
    private LocalDateTime dataHora;
    private Usuario usuario;
    private final List<ItemVenda> itens = new ArrayList<>();
    private LocalDateTime canceladaEm;
    private MotivoCancelamento motivoCancelamento;

    public Venda() {
    }

    public Venda(int id, LocalDateTime dataHora, Usuario usuario) {
        this.id = id;
        this.dataHora = dataHora;
        this.usuario = usuario;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public LocalDateTime getDataHora() {
        return dataHora;
    }

    public void setDataHora(LocalDateTime dataHora) {
        this.dataHora = dataHora;
    }

    public String getData() {
        return dataHora == null ? "" : dataHora.format(DATA);
    }

    public String getHora() {
        return dataHora == null ? "" : dataHora.format(HORA);
    }

    public Usuario getUsuario() {
        return usuario;
    }

    public void setUsuario(Usuario usuario) {
        this.usuario = usuario;
    }

    public List<ItemVenda> getItens() {
        return itens;
    }

    public void adicionarItem(ItemVenda item) {
        itens.add(item);
    }

    public int getQuantidadeItens() {
        int total = 0;
        for (ItemVenda item : itens) {
            total += item.getQuantidade();
        }
        return total;
    }

    public BigDecimal getTotal() {
        BigDecimal total = BigDecimal.ZERO;
        for (ItemVenda item : itens) {
            total = total.add(item.getSubtotal());
        }
        return total;
    }

    public LocalDateTime getCanceladaEm() {
        return canceladaEm;
    }

    public String getDataCancelamento() {
        return canceladaEm == null ? "" : canceladaEm.format(DATA);
    }

    public MotivoCancelamento getMotivoCancelamento() {
        return motivoCancelamento;
    }

    public void cancelar(LocalDateTime quando, MotivoCancelamento motivo) {
        this.canceladaEm = quando;
        this.motivoCancelamento = motivo;
    }

    public boolean isCancelada() {
        return canceladaEm != null;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Venda)) return false;
        Venda outra = (Venda) o;
        return id != 0 && id == outra.id;
    }

    @Override
    public int hashCode() {
        return Integer.hashCode(id);
    }

    @Override
    public String toString() {
        return "Venda{id=" + id + ", dataHora=" + dataHora + ", usuario="
                + (usuario != null ? usuario.getId() : "nenhum") + ", itens=" + itens.size()
                + ", cancelada=" + isCancelada() + "}";
    }
}
