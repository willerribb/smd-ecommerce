package ufc.dao;

import ufc.modelo.Categoria;
import ufc.modelo.ItemVenda;
import ufc.modelo.MotivoCancelamento;
import ufc.modelo.Produto;
import ufc.modelo.Usuario;
import ufc.modelo.Venda;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

/**
 * DAO dos pedidos e dos seus itens.
 */
public class VendaDAO {

    private static final String SELECT_COMPLETO =
            "SELECT v.id, v.data_hora, v.cancelada_em, v.motivo_cancelamento, "
          + "       u.id AS usuario_id, u.nome AS usuario_nome, u.login AS usuario_login, "
          + "       u.email AS usuario_email, u.endereco AS usuario_endereco, "
          + "       iv.quantidade AS item_quantidade, iv.preco AS item_preco, "
          + "       p.id AS produto_id, p.descricao, p.preco AS produto_preco, p.quantidade AS produto_estoque, "
          + "       p.foto, p.ativo, c.id AS categoria_id, c.nome AS categoria_nome "
          + "FROM venda v "
          + "JOIN usuario u ON u.id = v.usuario_id "
          + "JOIN item_venda iv ON iv.venda_id = v.id "
          + "JOIN produto p ON p.id = iv.produto_id "
          + "JOIN categoria c ON c.id = p.categoria_id ";

    private static final String ORDEM = "ORDER BY v.data_hora DESC, v.id DESC, p.descricao";

    public int finalizar(int usuarioId, Map<Integer, Integer> quantidades) throws EstoqueInsuficienteException {
        String sqlVenda = "INSERT INTO venda (usuario_id) VALUES (?)";
        String sqlEstoque = "UPDATE produto SET quantidade = quantidade - ? "
                          + "WHERE id = ? AND ativo AND quantidade >= ? RETURNING preco";
        String sqlItem = "INSERT INTO item_venda (venda_id, produto_id, quantidade, preco) VALUES (?, ?, ?, ?)";

        Map<Integer, Integer> ordenadas = new TreeMap<>(quantidades);

        try (Connection conn = ConnectionFactory.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement stmtVenda = conn.prepareStatement(sqlVenda, new String[] {"id"});
                 PreparedStatement stmtEstoque = conn.prepareStatement(sqlEstoque);
                 PreparedStatement stmtItem = conn.prepareStatement(sqlItem)) {

                stmtVenda.setInt(1, usuarioId);
                stmtVenda.executeUpdate();
                int vendaId;
                try (ResultSet chaves = stmtVenda.getGeneratedKeys()) {
                    chaves.next();
                    vendaId = chaves.getInt(1);
                }

                for (Map.Entry<Integer, Integer> item : ordenadas.entrySet()) {
                    BigDecimal preco;
                    stmtEstoque.setInt(1, item.getValue());
                    stmtEstoque.setInt(2, item.getKey());
                    stmtEstoque.setInt(3, item.getValue());
                    try (ResultSet rs = stmtEstoque.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            throw new EstoqueInsuficienteException(item.getKey());
                        }
                        preco = rs.getBigDecimal("preco");
                    }

                    stmtItem.setInt(1, vendaId);
                    stmtItem.setInt(2, item.getKey());
                    stmtItem.setInt(3, item.getValue());
                    stmtItem.setBigDecimal(4, preco);
                    stmtItem.executeUpdate();
                }

                conn.commit();
                return vendaId;

            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException e) {
            ErrosBanco.registrar("VendaDAO.finalizar", e);
            return 0;
        }
    }

    // lista as vendas do usuario
    public List<Venda> listarDoUsuario(int usuarioId) {
        String sql = SELECT_COMPLETO + "WHERE v.usuario_id = ? " + ORDEM;

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, usuarioId);
            try (ResultSet rs = stmt.executeQuery()) {
                return new ArrayList<>(mapearVendas(rs).values());
            }

        } catch (SQLException e) {
            ErrosBanco.registrar("VendaDAO.listarDoUsuario", e);
            return new ArrayList<>();
        }
    }

    // lista as vendas do sistema p/ o admin
    public List<Venda> listarTodas(LocalDate de, LocalDate ate) {
        String sql = SELECT_COMPLETO + "WHERE TRUE ";
        if (de != null) {
            sql += "AND v.data_hora >= ? ";
        }
        if (ate != null) {
            sql += "AND v.data_hora < ? ";
        }
        sql += ORDEM;

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            int i = 1;
            if (de != null) {
                stmt.setDate(i++, Date.valueOf(de));
            }
            if (ate != null) {
                stmt.setDate(i, Date.valueOf(ate.plusDays(1))); // until the end of the last day
            }
            try (ResultSet rs = stmt.executeQuery()) {
                return new ArrayList<>(mapearVendas(rs).values());
            }

        } catch (SQLException e) {
            ErrosBanco.registrar("VendaDAO.listarTodas", e);
            return new ArrayList<>();
        }
    }

    public Venda findById(int id) {
        String sql = SELECT_COMPLETO + "WHERE v.id = ? " + ORDEM;

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                Map<Integer, Venda> vendas = mapearVendas(rs);
                return vendas.get(id);
            }

        } catch (SQLException e) {
            ErrosBanco.registrar("VendaDAO.findById", e);
            return null;
        }
    }

    public boolean cancelar(int id, MotivoCancelamento motivo) {
        String sqlVenda = "UPDATE venda SET cancelada_em = CURRENT_TIMESTAMP, motivo_cancelamento = ? "
                        + "WHERE id = ? AND cancelada_em IS NULL";
        String sqlEstoque = "UPDATE produto p SET quantidade = p.quantidade + iv.quantidade "
                          + "FROM item_venda iv WHERE iv.venda_id = ? AND iv.produto_id = p.id";

        try (Connection conn = ConnectionFactory.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement stmtVenda = conn.prepareStatement(sqlVenda);
                 PreparedStatement stmtEstoque = conn.prepareStatement(sqlEstoque)) {

                stmtVenda.setString(1, motivo.name());
                stmtVenda.setInt(2, id);
                if (stmtVenda.executeUpdate() == 0) {
                    conn.rollback(); // not found or already canceled
                    return false;
                }
                if (motivo.isDevolveEstoque()) {
                    stmtEstoque.setInt(1, id);
                    stmtEstoque.executeUpdate();
                }
                conn.commit();
                return true;

            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException e) {
            ErrosBanco.registrar("VendaDAO.cancelar", e);
            return false;
        }
    }

    private Map<Integer, Venda> mapearVendas(ResultSet rs) throws SQLException {
        Map<Integer, Venda> vendas = new LinkedHashMap<>();
        while (rs.next()) {
            int id = rs.getInt("id");
            Venda venda = vendas.get(id);
            if (venda == null) {
                venda = mapearVenda(rs);
                vendas.put(id, venda);
            }
            venda.adicionarItem(mapearItem(rs));
        }
        return vendas;
    }

    private Venda mapearVenda(ResultSet rs) throws SQLException {
        Usuario usuario = new Usuario(
                rs.getInt("usuario_id"),
                rs.getString("usuario_nome"),
                rs.getString("usuario_login"),
                null,
                rs.getString("usuario_email"),
                rs.getString("usuario_endereco"),
                false,
                true
        );
        Venda venda = new Venda(rs.getInt("id"), rs.getTimestamp("data_hora").toLocalDateTime(), usuario);
        Timestamp canceladaEm = rs.getTimestamp("cancelada_em");
        if (canceladaEm != null) {
            venda.cancelar(canceladaEm.toLocalDateTime(),
                    MotivoCancelamento.deNome(rs.getString("motivo_cancelamento")));
        }
        return venda;
    }

    private ItemVenda mapearItem(ResultSet rs) throws SQLException {
        Categoria categoria = new Categoria(rs.getInt("categoria_id"), rs.getString("categoria_nome"));
        Produto produto = new Produto(
                rs.getInt("produto_id"),
                rs.getString("descricao"),
                rs.getBigDecimal("produto_preco"),
                rs.getInt("produto_estoque"),
                rs.getString("foto"),
                categoria
        );
        produto.setAtivo(rs.getBoolean("ativo"));
        return new ItemVenda(produto, rs.getInt("item_quantidade"), rs.getBigDecimal("item_preco"));
    }
}