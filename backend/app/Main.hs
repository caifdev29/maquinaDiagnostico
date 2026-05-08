{-# LANGUAGE DataKinds #-}
{-# LANGUAGE TypeOperators #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DeriveGeneric #-}

import Servant
import Network.Wai
import Network.Wai.Handler.Warp
import Network.Wai.Middleware.Cors
import Data.Aeson (ToJSON, FromJSON)
import GHC.Generics (Generic)
import Data.Text (Text)
-- Se cambió 'import Data.Text qualified as T' por la sintaxis estándar:
import qualified Data.Text as T
import Data.Char (toLower)
import Control.Monad.IO.Class (liftIO)

-- =========================
-- MODELOS DE DATOS (JSON)
-- =========================

newtype SintomasInput = SintomasInput
  { syntoms :: [String]
  } deriving (Generic, Show)

instance FromJSON SintomasInput

data ResultadoDiagnostico = ResultadoDiagnostico
  { enfermedad      :: String
  , recomendaciones :: String
  } deriving (Generic, Show)

instance ToJSON ResultadoDiagnostico

-- =========================
-- LÓGICA DEL SISTEMA EXPERTO
-- =========================

determinarEnfermedad :: [String] -> String
determinarEnfermedad lista
    | "fiebre" `elem` lista && "tos" `elem` lista = "Gripe"
    | "dolor de cabeza" `elem` lista && "fiebre" `elem` lista = "Migraña"
    | "dificultad para respirar" `elem` lista = "Neumonía"
    | otherwise = "no identificado"

determinarRecomendacion :: String -> String
determinarRecomendacion "Gripe" = "Descanso, hidratación y paracetamol."
determinarRecomendacion "Migraña" = "Evitar luces brillantes y tomar ibuprofeno."
determinarRecomendacion "Neumonía" = "Consulta urgente con un médico."  
determinarRecomendacion _ = "Consulte a un médico para un diagnóstico adecuado."

-- =========================
-- IMPLEMENTACIÓN DE LA API
-- =========================

type API = 
       "saludo" :> Get '[PlainText] Text
  :<|> "diagnosticar" :> ReqBody '[JSON] SintomasInput :> Post '[JSON] ResultadoDiagnostico

server :: Server API
server = saludoHandler :<|> diagnosticoHandler
  where
    saludoHandler = return "Servidor de Diagnóstico Haskell Activo - Mayo 2026"
    
    diagnosticoHandler (SintomasInput listaOriginal) = do
      -- Normalizamos a minúsculas
      let lista = map (map toLower) listaOriginal
      liftIO $ putStrLn $ "Procesando síntomas: " ++ show lista
      
      let enf = determinarEnfermedad lista
      let rec = determinarRecomendacion enf
      return $ ResultadoDiagnostico enf rec

-- Configuración de CORS
corsMiddleware :: Middleware
corsMiddleware = cors (const $ Just simpleCorsResourcePolicy
  { corsOrigins = Nothing 
  , corsMethods = ["GET", "POST", "OPTIONS"]
  , corsRequestHeaders = ["Content-Type", "Authorization"]
  })

app :: Application
app = corsMiddleware $ serve (Proxy :: Proxy API) server

main :: IO ()
main = do
  putStrLn "Servidor corriendo en http://localhost:8080/"
  run 8080 app