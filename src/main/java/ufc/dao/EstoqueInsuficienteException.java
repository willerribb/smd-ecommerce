package ufc.dao;

/**
 * Exceção lançada quando um produto não tem estoque suficiente para a compra.
 */
public class EstoqueInsuficienteException extends Exception {

    private static final long serialVersionUID = 1L;

    private final int produtoId;

    public EstoqueInsuficienteException(int produtoId) {
        super("Estoque insuficiente para o produto " + produtoId);
        this.produtoId = produtoId;
    }

    public int getProdutoId() {
        return produtoId;
    }
}
