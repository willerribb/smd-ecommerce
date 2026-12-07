package ufc.dao;

import java.sql.SQLException;

/**
 * Registro dos erros de banco dos DAOs.
 */
final class ErrosBanco {

    private ErrosBanco() {
    }

    static void registrar(String onde, SQLException e) {
        System.err.println("Erro em " + onde + " [SQLState " + e.getSQLState() + "]: " + e.getMessage());
    }
}
