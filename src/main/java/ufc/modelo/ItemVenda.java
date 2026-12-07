package ufc.modelo;

import java.math.BigDecimal;

/**
 * Item de um pedido ou do carrinho.
 */
public class ItemVenda {

    private Produto produto;
    private int quantidade;
    private BigDecimal preco;

    public ItemVenda() {
    }

    public ItemVenda(Produto produto, int quantidade, BigDecimal preco) {
        this.produto = produto;
        this.quantidade = quantidade;
        this.preco = preco;
    }

    public Produto getProduto() {
        return produto;
    }

    public void setProduto(Produto produto) {
        this.produto = produto;
    }

    public int getQuantidade() {
        return quantidade;
    }

    public void setQuantidade(int quantidade) {
        this.quantidade = quantidade;
    }

    public BigDecimal getPreco() {
        return preco;
    }

    public void setPreco(BigDecimal preco) {
        this.preco = preco;
    }

    public BigDecimal getSubtotal() {
        return preco.multiply(BigDecimal.valueOf(quantidade));
    }

    @Override
    public String toString() {
        return "ItemVenda{produto=" + (produto != null ? produto.getId() : "nenhum")
                + ", quantidade=" + quantidade + ", preco=" + preco + "}";
    }
}
