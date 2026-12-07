package ufc.util;

import org.mindrot.jbcrypt.BCrypt;

/**
 * Hash e verificação de senhas.
 */
public final class Senha {

    private static final int CUSTO = 12;

    private Senha() {
    }

    public static String generateHash (String password) {
        return BCrypt.hashpw(password, BCrypt.gensalt(CUSTO));
    }

    public static boolean match (String password, String hash) {
        if (password == null || hash == null) return false;

        try {
            return BCrypt.checkpw(password, hash);
        } catch (IllegalArgumentException e) {
            return false;
        }
    }
}