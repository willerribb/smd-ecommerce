package ufc.modelo;

/**
 * Motivos de cancelamento de um pedido.
 */
public enum MotivoCancelamento {

    SOLICITADO_PELO_CLIENTE("Solicitado pelo cliente", true),
    PEDIDO_DUPLICADO("Pedido duplicado", true),
    ENDERECO_INVALIDO("Endereço de entrega inválido", true),
    PRODUTO_DANIFICADO("Produto danificado", false),
    EXTRAVIADO("Extraviado na entrega", false);

    private final String descricao;
    private final boolean devolveEstoque;

    MotivoCancelamento(String descricao, boolean devolveEstoque) {
        this.descricao = descricao;
        this.devolveEstoque = devolveEstoque;
    }

    public String getDescricao() {
        return descricao;
    }

    public boolean isDevolveEstoque() {
        return devolveEstoque;
    }

    public String getNome() {
        return name();
    }

    public static MotivoCancelamento deNome(String nome) {
        for (MotivoCancelamento motivo : values()) {
            if (motivo.name().equals(nome)) {
                return motivo;
            }
        }
        return null;
    }
}
