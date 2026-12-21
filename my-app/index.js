const express = require("express");

const app = express();

app.get("/", (req, res) => {
  //just trying to change the digest with random additions to the code base

         
         res.json({ status: "ok" });
});

app.listen(3000, () => {
  console.log("Listening on port 3000");
});
