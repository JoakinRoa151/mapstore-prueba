const path = require("path");

const themeEntries = require('./MapStore2/build/themes.js').themeEntries;
const extractThemesPlugin = require('./MapStore2/build/themes.js').extractThemesPlugin;
const ModuleFederationPlugin = require('./MapStore2/build/moduleFederation').plugin;
const HtmlWebpackPlugin = require('html-webpack-plugin');
const { devServer } = require('./MapStore2/build/devServer');

const paths = {
    base: __dirname,
    dist: path.join(__dirname, "dist"),
    framework: path.join(__dirname, "MapStore2", "web", "client"),
    code: [path.join(__dirname, "js"), path.join(__dirname, "MapStore2", "web", "client")]
};

const favicon = path.join(__dirname, "assets", "img", "favicon.png");

module.exports = require('./MapStore2/build/buildConfig')({
    bundles: {
        'mapstore-prueba': path.join(__dirname, "js", "app"),
        'mapstore-prueba-embedded': path.join(__dirname, "js", "embedded"),
        'mapstore-prueba-api': path.join(__dirname, "MapStore2", "web", "client", "product", "api"),
        'geostory-embedded': path.join(__dirname, "js", "geostoryEmbedded"),
        "dashboard-embedded": path.join(__dirname, "js", "dashboardEmbedded")
    },
    themeEntries,
    paths,
    plugins: [extractThemesPlugin, ModuleFederationPlugin],
    prod: true,
    publicPath: undefined,
    cssPrefix: '.mapstore-prueba',
    prodPlugins: [
        new HtmlWebpackPlugin({
            template: path.join(__dirname, 'indexTemplate.html'),
            chunks: ['mapstore-prueba'],
            publicPath: 'dist/',
            inject: "body",
            hash: true,
            favicon
        }),
        new HtmlWebpackPlugin({
            template: path.join(__dirname, 'embeddedTemplate.html'),
            chunks: ['mapstore-prueba-embedded'],
            publicPath: 'dist/',
            inject: "body",
            hash: true,
            filename: 'embedded.html',
            favicon
        }),
        new HtmlWebpackPlugin({
            template: path.join(__dirname, 'apiTemplate.html'),
            chunks: ['mapstore-prueba-api'],
            publicPath: 'dist/',
            inject: 'body',
            hash: true,
            filename: 'api.html',
            favicon
        }),
        new HtmlWebpackPlugin({
            template: path.join(__dirname, 'geostory-embedded-template.html'),
            chunks: ['geostory-embedded'],
            publicPath: 'dist/',
            inject: "body",
            hash: true,
            filename: 'geostory-embedded.html',
            favicon
        }),
        new HtmlWebpackPlugin({
            template: path.join(__dirname, 'dashboard-embedded-template.html'),
            chunks: ['dashboard-embedded'],
            publicPath: 'dist/',
            inject: 'body',
            hash: true,
            filename: 'dashboard-embedded.html',
            favicon
        })
    ],
    alias: {
        "@mapstore/patcher": path.resolve(__dirname, "node_modules", "@mapstore", "patcher"),
        "@mapstore": path.resolve(__dirname, "MapStore2", "web", "client"),
        "@js": path.resolve(__dirname, "js")
    },
    devServer: {
        devMiddleware: { publicPath: '/dist/' },
        ...devServer,
        // serve the project root as static content, excluding backend build
        // and log files whose changes would trigger a full page reload
        static: [{
            directory: __dirname,
            watch: {
                ignored: [
                    '**/web/target/**',
                    '**/logs/**',
                    '**/*.log',
                    '**/node_modules/**',
                    '**/.git/**'
                ]
            }
        }]
    }
});
