package ufc.dao;

import ufc.modelo.Categoria;
import ufc.modelo.Produto;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * DAO dos produtos.
 */
public class ProdutoDAO {

    private static final String SELECT_COM_CATEGORIA =
            "SELECT p.id, p.descricao, p.preco, p.quantidade, p.foto, p.ativo, "
          + "       c.id AS categoria_id, c.nome AS categoria_nome "
          + "FROM produto p "
          + "JOIN categoria c ON c.id = p.categoria_id ";

    // lista os produtos por categoria e em ordem alfabética
    public List<Produto> listarDisponiveis() {
        String sql = SELECT_COM_CATEGORIA + "WHERE p.ativo AND p.quantidade > 0 ORDER BY c.nome, p.descricao";
        List<Produto> produtos = new ArrayList<>();

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                produtos.add(mapear(rs));
            }

        } catch (SQLException e) {
            ErrosBanco.registrar("ProdutoDAO.listarDisponiveis", e);
        }
        return produtos;
    }

    public List<Produto> buscarDisponiveis(String texto) {
        String sql = SELECT_COM_CATEGORIA
                   + "WHERE p.ativo AND p.quantidade > 0 AND p.descricao ILIKE ? ORDER BY p.descricao";
        List<Produto> produtos = new ArrayList<>();

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            String escapado = texto.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
            stmt.setString(1, "%" + escapado + "%");
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    produtos.add(mapear(rs));
                }
            }

        } catch (SQLException e) {
            ErrosBanco.registrar("ProdutoDAO.buscarDisponiveis", e);
        }
        return produtos;
    }

    // gera o relatório de produtos sem estoque
    public List<Produto> listarSemEstoque() {
        String sql = SELECT_COM_CATEGORIA + "WHERE p.ativo AND p.quantidade = 0 ORDER BY p.descricao";
        List<Produto> produtos = new ArrayList<>();

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                produtos.add(mapear(rs));
            }

        } catch (SQLException e) {
            ErrosBanco.registrar("ProdutoDAO.listarSemEstoque", e);
        }
        return produtos;
    }

    public Map<Integer, Produto> listarPorIds(Collection<Integer> ids) {
        String sql = SELECT_COM_CATEGORIA + "WHERE p.id = ANY (?)";
        Map<Integer, Produto> produtos = new HashMap<>();

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setArray(1, conn.createArrayOf("integer", ids.toArray()));
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Produto produto = mapear(rs);
                    produtos.put(produto.getId(), produto);
                }
            }

        } catch (SQLException e) {
            ErrosBanco.registrar("ProdutoDAO.listarPorIds", e);
        }
        return produtos;
    }

    // lista os produtos na página de administração
    public List<Produto> listar(boolean ativos) {
        String sql = SELECT_COM_CATEGORIA + "WHERE p.ativo = ? ORDER BY p.descricao";
        List<Produto> produtos = new ArrayList<>();

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setBoolean(1, ativos);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    produtos.add(mapear(rs));
                }
            }

        } catch (SQLException e) {
            ErrosBanco.registrar("ProdutoDAO.listar", e);
        }
        return produtos;
    }

    public Produto findById(int id) {
        String sql = SELECT_COM_CATEGORIA + "WHERE p.id = ?";

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() ? mapear(rs) : null;
            }

        } catch (SQLException e) {
            ErrosBanco.registrar("ProdutoDAO.findById", e);
            return null;
        }
    }

    public boolean insert(Produto produto) {
        String sql = "INSERT INTO produto (descricao, preco, quantidade, foto, categoria_id) "
                   + "VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, new String[] {"id"})) {

            preencher(stmt, produto);
            if (stmt.executeUpdate() == 0) {
                return false;
            }

            try (ResultSet chaves = stmt.getGeneratedKeys()) {
                if (chaves.next()) {
                    produto.setId(chaves.getInt(1));
                }
            }
            return true;

        } catch (SQLException e) {
            ErrosBanco.registrar("ProdutoDAO.insert", e);
            return false;
        }
    }

    public boolean update(Produto produto) {
        String sql = "UPDATE produto SET descricao = ?, preco = ?, quantidade = ?, foto = ?, categoria_id = ? "
                   + "WHERE id = ?";

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            preencher(stmt, produto);
            stmt.setInt(6, produto.getId());
            return stmt.executeUpdate() > 0;

        } catch (SQLException e) {
            ErrosBanco.registrar("ProdutoDAO.update", e);
            return false;
        }
    }

    public ResultadoExclusao delete(int id) {
        boolean vendido = foiVendido(id);
        String sql = vendido
                ? "UPDATE produto SET ativo = FALSE WHERE id = ?"
                : "DELETE FROM produto WHERE id = ?";

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, id);
            if (stmt.executeUpdate() == 0) {
                return ResultadoExclusao.FALHOU;
            }
            return vendido ? ResultadoExclusao.DESATIVADO : ResultadoExclusao.EXCLUIDO;

        } catch (SQLException e) {
            ErrosBanco.registrar("ProdutoDAO.delete", e);
            return ResultadoExclusao.FALHOU;
        }
    }

    public boolean reativar(int id) {
        String sql = "UPDATE produto SET ativo = TRUE WHERE id = ?";

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;

        } catch (SQLException e) {
            ErrosBanco.registrar("ProdutoDAO.reativar", e);
            return false;
        }
    }

    private boolean foiVendido(int id) {
        String sql = "SELECT 1 FROM item_venda WHERE produto_id = ?";

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next();
            }

        } catch (SQLException e) {
            ErrosBanco.registrar("ProdutoDAO.foiVendido", e);
            return false;
        }
    }

    private void preencher(PreparedStatement stmt, Produto produto) throws SQLException {
        stmt.setString(1, produto.getDescricao());
        stmt.setBigDecimal(2, produto.getPreco());
        stmt.setInt(3, produto.getQuantidade());
        if (produto.getFoto() == null) {
            stmt.setNull(4, Types.VARCHAR);
        } else {
            stmt.setString(4, produto.getFoto());
        }
        stmt.setInt(5, produto.getCategoria().getId());
    }

    private Produto mapear(ResultSet rs) throws SQLException {
        Categoria categoria = new Categoria(rs.getInt("categoria_id"), rs.getString("categoria_nome"));
        Produto produto = new Produto(
                rs.getInt("id"),
                rs.getString("descricao"),
                rs.getBigDecimal("preco"),
                rs.getInt("quantidade"),
                rs.getString("foto"),
                categoria
        );
        produto.setAtivo(rs.getBoolean("ativo"));
        return produto;
    }
}
