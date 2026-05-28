const express = require('express')
const dotenv = require('dotenv')
const { exec } = require('child_process')
const { Resend } = require('resend')

dotenv.config()

const app = express()
const resend = new Resend(process.env.RESEND_API_KEY)

const PORT = process.env.SERVER_PORT || 3000

function validateToken(req, res) {
    if (req.query.token !== process.env.API_SECRET) {
        res.status(403).send('Forbidden')
        return false
    }
    return true
}

async function sendEmail(subject, html, recipients) {
    try {
        const { data, error } = await resend.emails.send({
            from: 'Darryl <help@darrylmathias.tech>',
            to: [ 'deannamat10@gmail.com', 'darrylmathias04@gmail.com'],
            subject,
            html
        })

        if (error) {
            console.error(error)
            return
        }

        console.log(data)
    } catch (err) {
        console.error(err)
    }
}

app.get('/health', (req, res) => {
    res.send(`Monitoring service active on port ${PORT}`)
})

app.get('/charge-alert', async (req, res) => {
    if (!validateToken(req, res)) return

    const { state, percent } = req.query

    await sendEmail(
        'Server charging status',
        `<h2>${state} : ${percent}% at ${new Date().toISOString()}</h2>`
    )

    res.status(200).send('Charge alert sent')
})

app.get('/temp-alert', async (req, res) => {
    if (!validateToken(req, res)) return

    const { temp } = req.query

    await sendEmail(
        'Server critical temperature reached',
        `<h2>Server crossed threshold temperature: ${temp}°C</h2>`
    )

    res.status(200).send('Temperature alert sent')
})

app.get('/stats', async (req, res) => {
    if (!validateToken(req, res)) return

    exec(
        'bash /data/data/com.termux/files/home/darry/apps/Portfolio-Monitoring-Service/scripts/stats.sh',
        { timeout: 60 * 1000 },
        (err, stdout, stderr) => {
            if (err) {
                console.error(err)
                return res.status(500).json({
                    success: false,
                    error: `Could not retrieve stats, ${err}`
                })
            }

            res.status(200).json({
                success: true,
                data: stdout.trim()
            })
        }
    )
})

app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`)
})