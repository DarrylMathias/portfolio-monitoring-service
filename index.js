const express = require('express')
const dotenv = require('dotenv')
const crypto = require('crypto')
const { exec } = require('child_process')
const { Resend } = require('resend')
const rateLimit = require('express-rate-limit')

dotenv.config()

const app = express()
app.set('trust proxy', 1)
const resend = new Resend(process.env.RESEND_API_KEY)

const PORT = process.env.SERVER_PORT || 3000

const statsLimiter = rateLimit({
    windowMs: 15 * 1000, // 15 seconds
    max: 3,              // 1 request per window
    standardHeaders: true,
    legacyHeaders: false,
    message: {
        success: false,
        error: 'Rate limit exceeded. Try again in a few seconds.'
    }
})

const alertLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 10,
    standardHeaders: true,
    legacyHeaders: false,
    message: 'Too many alert requests. Please wait.'
})

function validateToken(req, res) {
    const secret = process.env.API_SECRET
    if (!secret) {
        res.status(500).send('API_SECRET not configured')
        return false
    }

    let token = ''
    const authHeader = req.headers['authorization']
    if (authHeader && authHeader.startsWith('Bearer ')) {
        token = authHeader.slice(7)
    } else if (req.headers['x-api-secret']) {
        token = String(req.headers['x-api-secret'])
    } else if (req.query && req.query.token) {
        token = String(req.query.token)
    }

    if (!token) {
        res.status(403).send('Forbidden')
        return false
    }

    const tokenBuf = Buffer.from(token)
    const secretBuf = Buffer.from(secret)
    if (tokenBuf.length !== secretBuf.length || !crypto.timingSafeEqual(tokenBuf, secretBuf)) {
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

app.get('/charge-alert', alertLimiter, async (req, res) => {
    if (!validateToken(req, res)) return

    const state = String(req.query.state || '').replace(/[^a-zA-Z0-9_-]/g, '').slice(0, 32)
    const percent = parseInt(req.query.percent, 10)
    const safePercent = (!isNaN(percent) && percent >= 0 && percent <= 100) ? percent : 'N/A'

    console.log('Sent charge alert')
    await sendEmail(
        'Server charging status',
        `<h2>${state} : ${safePercent}% at ${new Date().toISOString()}</h2>`
    )

    res.status(200).send('Charge alert sent')
})

app.get('/temp-alert', alertLimiter, async (req, res) => {
    if (!validateToken(req, res)) return

    const tempNum = parseFloat(req.query.temp)
    const safeTemp = (!isNaN(tempNum) && tempNum >= -20 && tempNum <= 120) ? tempNum.toFixed(1) : 'Unknown'

    console.log('Sent temperature alert')
    await sendEmail(
        'Server critical temperature reached',
        `<h2>Server crossed threshold temperature: ${safeTemp}°C</h2>`
    )

    res.status(200).send('Temperature alert sent')
})

app.get('/stats', statsLimiter, async (req, res) => {

    exec(
        'bash /data/data/com.termux/files/home/darry/apps/portfolio-monitoring-service/scripts/stats.sh',
        { timeout: 60 * 1000 },
        (err, stdout, stderr) => {
            if (err) {
                console.error(err)
                return res.status(500).json({
                    success: false,
                    error: `Could not retrieve stats, ${err}`
                })
            }

	    const parsed = JSON.parse(stdout)
            res.status(200).json({
                success: true,
                data: parsed
            })
        }
    )
})

app.listen(PORT, '127.0.0.1', () => {
    console.log(`Server running on 127.0.0.1:${PORT}`)
})
