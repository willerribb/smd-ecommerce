package ufc.dao;

import ufc.modelo.ComprasCliente;
import ufc.modelo.RecebidoDia;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO dos relatórios do administrador.
 */
public class RelatorioDAO {

    public List<ComprasCliente> comprasPorCliente(LocalDate de, LocalDate ate) {
        String sql = "SELECT u.id, u.nome, u.login, COUNT(DISTINCT v.id) AS compras, "
                   + "       SUM(iv.preco * iv.quantidade) AS total "
                   + "FROM venda v "
                   + "JOIN usuario u ON u.id = v.usuario_id "
                   + "JOIN item_venda iv ON iv.venda_id = v.id "
                   + "WHERE v.cancelada_em IS NULL AND v.data_hora >= ? AND v.data_hora < ? "
                   + "GROUP BY u.id, u.nome, u.login "
                   + "ORDER BY compras DESC, total DESC, u.nome";
        List<ComprasCliente> linhas = new ArrayList<>();

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setDate(1, Date.valueOf(de));
            stmt.setDate(2, Date.valueOf(ate.plusDays(1)));
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    linhas.add(new ComprasCliente(rs.getInt("id"), rs.getString("nome"), rs.getString("login"),
                            rs.getInt("compras"), rs.getBigDecimal("total")));
                }
            }

        } catch (SQLException e) {
            ErrosBanco.registrar("RelatorioDAO.comprasPorCliente", e);
        }
        return linhas;
    }

    public List<RecebidoDia> recebidoPorDia(LocalDate de, LocalDate ate) {
        String sql = "SELECT CAST(v.data_hora AS DATE) AS dia, COUNT(DISTINCT v.id) AS pedidos, "
                   + "       SUM(iv.preco * iv.quantidade) AS valor "
                   + "FROM venda v "
                   + "JOIN item_venda iv ON iv.venda_id = v.id "
                   + "WHERE v.cancelada_em IS NULL AND v.data_hora >= ? AND v.data_hora < ? "
                   + "GROUP BY dia "
                   + "ORDER BY dia";
        List<RecebidoDia> linhas = new ArrayList<>();

        try (Connection conn = ConnectionFactory.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setDate(1, Date.valueOf(de));
            stmt.setDate(2, Date.valueOf(ate.plusDays(1)));
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    linhas.add(new RecebidoDia(rs.getDate("dia").toLocalDate(), rs.getInt("pedidos"),
                            rs.getBigDecimal("valor")));
                }
            }

        } catch (SQLException e) {
            ErrosBanco.registrar("RelatorioDAO.recebidoPorDia", e);
        }
        return linhas;
    }
}
