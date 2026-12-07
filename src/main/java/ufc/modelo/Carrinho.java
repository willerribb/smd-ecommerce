package ufc.modelo;

import java.math.BigDecimal;
import java.util.List;

/**
 * Carrinho de compras.
 */
public class Carrinho {

    private final List<ItemVenda> itens;

    public Carrinho(List<ItemVenda> itens) {
        this.itens = itens;
    }

    public List<ItemVenda> getItens() {
        return itens;
    }

    public boolean isVazio() {
        return itens.isEmpty();
    }

    public int getQuantidadeTotal() {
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

    public boolean contem(int produtoId) {
        for (ItemVenda item : itens) {
            if (item.getProduto().getId() == produtoId) {
                return true;
            }
        }
        return false;
    }
}
