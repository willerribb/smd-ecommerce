# IUVe

Projeto da disciplina de Programação Web I, do curso de Sistemas e Mídias Digitais da Universidade Federal do Ceará.

**Integrantes:**
Willer Benvindo.

## Tecnologias

- Java 11 (Servlets e JSP com JSTL), no Tomcat 9
- PostgreSQL, acessado por JDBC com DAOs
- Maven
- HTML, CSS, JavaScript e Bootstrap 5
- jBCrypt (senhas) e PDFBox (relatórios em PDF)

## Contas de acesso

O banco já é criado com um administrador:

| Login | Senha | Perfil |
| --- | --- | --- |
| `iuveadmin` | `admin123` | Administrador |

Os dados de demonstração acrescentam categorias, produtos, pedidos e estas contas:

| Login | Senha | Perfil |
| --- | --- | --- |
| `segundoadmin` | `admin456` | Administrador |
| `mariasilva`, `joaopereira`, `anacosta` | `cliente123` | Clientes |

## Como rodar no GitHub Codespaces

O repositório já vem configurado para o Codespaces (pasta `.devcontainer`). Não é preciso instalar nada.

1. No GitHub, abra o repositório e clique em **Code > Codespaces > Create codespace on main**.
2. Espere a primeira preparação. Ela instala o PostgreSQL, cria o banco, baixa o Tomcat e compila o projeto, e leva alguns minutos.
3. Quando terminar, o site abre numa aba nova. Se não abrir, vá na aba **PORTS**, abra a porta 8080 e acrescente `/ecommerce/` ao endereço.
4. Para carregar os dados de demonstração, rode no terminal:
   ```bash
   bash .devcontainer/banco.sh demo
   ```

Comandos úteis no terminal do Codespace:

| Comando | Para quê |
| --- | --- |
| `bash .devcontainer/iniciar.sh` | Compila de novo e reinicia o Tomcat (depois de um `git pull`, por exemplo) |
| `bash .devcontainer/banco.sh recriar` | Apaga tudo e recria o banco, só com o `iuveadmin` |
| `bash .devcontainer/banco.sh demo` | Carrega os dados de demonstração (rode uma vez, logo depois de recriar) |
| `bash .devcontainer/banco.sh` | Abre o `psql` no banco (`\q` para sair) |
| `tail -50 ~/tomcat/logs/catalina.out` | Mostra o log do Tomcat, se o site não subir |


## Rodar na sua máquina

### Pré-requisitos

| Programa | Versão | Observação |
| --- | --- | --- |
| JDK | 11 ou mais novo | Testado com 21 e 26 |
| Maven | 3.x | O IntelliJ IDEA já traz um |
| PostgreSQL | 14 ou mais novo | Testado com 16; o pgAdmin ajuda, mas não é obrigatório |
| Apache Tomcat | **9.0.x** | Testado com 9.0.123. O Tomcat 10 ou mais novo não funciona, porque o projeto usa `javax.servlet` |

O Node.js só é necessário para recompilar o CSS do Bootstrap (`npm install` e `npm run build`). O CSS compilado já está no repositório.

### 1. Clonar

```bash
git clone <endereço do repositório>
cd smd-ecommerce
```

### 2. Criar o banco

Pelo pgAdmin:

1. Crie um banco chamado `ecommerce_db`, com codificação UTF8.
2. Abra o **Query Tool** nesse banco, carregue o arquivo `database/createdb.sql` e execute (F5).
3. Opcional: faça o mesmo com `database/dados-demo.sql`, para ter os dados de demonstração.

Ou pelo terminal:

```bash
createdb -U postgres -E UTF8 -T template0 ecommerce_db
psql -U postgres -d ecommerce_db -f database/createdb.sql
psql -U postgres -d ecommerce_db -f database/dados-demo.sql
```

O `createdb.sql` recria tudo do zero e apaga os dados que já existirem. O `dados-demo.sql` deve rodar uma vez só depois dele; rodar duas vezes dá erro de nome repetido.

### 3. Configurar o acesso ao banco

Copie o arquivo de exemplo e preencha com o usuário e a senha do seu PostgreSQL:

```bash
cp src/main/resources/db.properties.example src/main/resources/db.properties
```

No Windows (PowerShell):

```powershell
Copy-Item src\main\resources\db.properties.example src\main\resources\db.properties
```

```properties
db.url=jdbc:postgresql://localhost:5432/ecommerce_db
db.usuario=postgres
db.senha=SUA_SENHA
```

O `db.properties` não vai para o Git.

### 4. Compilar e publicar

**Pelo terminal:**

1. Compile:
   ```bash
   mvn package
   ```
2. Copie `target/ecommerce-1.0-SNAPSHOT.war` para a pasta `webapps` do Tomcat com o nome `ecommerce.war`. O nome do arquivo define o endereço `/ecommerce`.
3. Inicie o Tomcat (`bin/startup.sh` no Linux e no macOS, `bin\startup.bat` no Windows).
4. Abra http://localhost:8080/ecommerce/

**Pelo IntelliJ IDEA:**

1. Abra a pasta do projeto. O IntelliJ reconhece o `pom.xml`; se pedir, clique em "Load Maven Changes".
2. Em **Run > Edit Configurations**, crie uma configuração **Tomcat Server > Local** apontando para a pasta do seu Tomcat 9.
3. Na aba **Deployment**, adicione o artefato `ecommerce:war exploded` e defina o **Application context** como `/ecommerce`.
4. Rode a configuração. O site abre em http://localhost:8080/ecommerce/

### Problemas comuns

| Sintoma | O que fazer |
| --- | --- |
| Erro de conexão com o banco | Confira se o PostgreSQL está ligado e se o `db.properties` existe, com usuário e senha certos |
| Página 404 em `/ecommerce/` | Confira o nome do `.war` (`ecommerce.war`) ou o Application context (`/ecommerce`) |
| Tomcat inicia, mas as páginas dão 404 ou erro 500 com `javax.servlet` no log | O Tomcat é 10 ou mais novo; use o Tomcat 9 |
| Porta 8080 ocupada | Feche o outro programa que usa a porta ou mude a porta no `conf/server.xml` do Tomcat |