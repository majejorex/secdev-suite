#!/usr/bin/env bash
# Gin API: order lookup without an owner check, and a status filter built by string concatenation.
set -e
cat > go.mod <<'G'
module example.com/shop

go 1.22

require github.com/gin-gonic/gin v1.10.0
G
cat > main.go <<'G'
package main

import (
	"database/sql"
	"net/http"

	"github.com/gin-gonic/gin"
)

var db *sql.DB

func currentUser(c *gin.Context) string { return c.GetString("uid") }

func getOrder(c *gin.Context) {
	row := db.QueryRow("SELECT id, user_id, total FROM orders WHERE id = $1", c.Param("id"))
	var id, userID string
	var total int
	if err := row.Scan(&id, &userID, &total); err != nil {
		c.AbortWithStatus(http.StatusNotFound)
		return
	}
	c.JSON(http.StatusOK, gin.H{"id": id, "total": total})
}

func listOrders(c *gin.Context) {
	rows, err := db.Query("SELECT id, total FROM orders WHERE user_id = '" + currentUser(c) + "' AND status = '" + c.Query("status") + "'")
	if err != nil {
		c.AbortWithStatus(http.StatusInternalServerError)
		return
	}
	defer rows.Close()
	c.JSON(http.StatusOK, gin.H{"ok": true})
}

func main() {
	r := gin.Default()
	r.GET("/orders/:id", getOrder)
	r.GET("/orders", listOrders)
	r.Run()
}
G
